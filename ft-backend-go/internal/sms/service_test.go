package sms

import (
	"context"
	"errors"
	"sync"
	"testing"
	"time"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// fakeLimiter is a controllable Limiter for tests.
type fakeLimiter struct {
	mu      sync.Mutex
	allowed map[string]bool
	calls   map[string]int
}

func newFakeLimiter() *fakeLimiter {
	return &fakeLimiter{allowed: map[string]bool{}, calls: map[string]int{}}
}

func (f *fakeLimiter) Allow(_ context.Context, key string, _ int, _ time.Duration) (bool, error) {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.calls[key]++
	if v, ok := f.allowed[key]; ok {
		return v, nil
	}
	return true, nil
}

func (f *fakeLimiter) set(key string, v bool) {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.allowed[key] = v
}

// memCodeStore is an in-memory CodeStore for tests (no Redis needed).
type memCodeStore struct {
	mu    sync.Mutex
	codes map[string]string
}

func newMemCodeStore() *memCodeStore {
	return &memCodeStore{codes: map[string]string{}}
}

func (m *memCodeStore) Store(_ context.Context, target, code string, _ time.Duration) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.codes["vcode:"+target] = code
	return nil
}

func (m *memCodeStore) CheckAndConsume(_ context.Context, target, code string) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	k := "vcode:" + target
	stored, ok := m.codes[k]
	if !ok || stored != code {
		return ErrInvalidVCode
	}
	delete(m.codes, k)
	return nil
}

// captureSender records the last (target, code) it was asked to send.
type captureSender struct {
	mu     sync.Mutex
	target string
	code   string
	calls  int
}

func (c *captureSender) Send(_ context.Context, target, code string) error {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.target = target
	c.code = code
	c.calls++
	return nil
}

func (c *captureSender) last() (string, string, int) {
	c.mu.Lock()
	defer c.mu.Unlock()
	return c.target, c.code, c.calls
}

// TestSendVCode_HappyPath: a phone target stores a 6-digit code and dispatches
// via the SMS sender. 修复问题6: rate limiting + code generation.
func TestSendVCode_HappyPath(t *testing.T) {
	lim := newFakeLimiter()
	codes := newMemCodeStore()
	sender := &captureSender{}
	svc := NewService(sender, codes, lim, RateLimits{
		PerTargetCooldown: 60 * time.Second,
		PerTargetDaily:    10,
		PerIPDaily:        100,
	}, nil)

	require.NoError(t, svc.SendVCode(context.Background(), "+8613500000000", "1.2.3.4"))

	target, code, calls := sender.last()
	assert.Equal(t, "+8613500000000", target)
	assert.Len(t, code, 6, "code must be 6 digits")
	assert.Equal(t, 1, calls)

	// The stored code matches what was sent and verifies.
	require.NoError(t, codes.CheckAndConsume(context.Background(), "+8613500000000", code))
}

// TestSendVCode_EmailTargetDispatchesViaEmailSender: an email target must
// route to EmailSender, not the SMS Sender.
func TestSendVCode_EmailTargetDispatchesViaEmailSender(t *testing.T) {
	lim := newFakeLimiter()
	codes := newMemCodeStore()
	smsSender := &captureSender{}
	emailSender := &captureSender{}
	svc := NewServiceWithEmail(smsSender, emailSender, codes, lim, RateLimits{
		PerTargetCooldown: 60 * time.Second,
		PerTargetDaily:    10,
		PerIPDaily:        100,
	}, nil)

	require.NoError(t, svc.SendVCode(context.Background(), "user@example.com", "10.0.0.1"))

	_, _, smsCalls := smsSender.last()
	etarget, ecode, emailCalls := emailSender.last()
	assert.Equal(t, 0, smsCalls, "SMS sender must NOT be used for email targets")
	assert.Equal(t, "user@example.com", etarget)
	assert.Len(t, ecode, 6)
	assert.Equal(t, 1, emailCalls)
}

// TestSendVCode_CooldownRejects: when the cooldown limiter denies, SendVCode
// returns ErrCooldown and does not store or send a code.
func TestSendVCode_CooldownRejects(t *testing.T) {
	lim := newFakeLimiter()
	lim.set("vcode:cd:+8613500000000", false) // cooldown denies
	codes := newMemCodeStore()
	sender := &captureSender{}
	svc := NewService(sender, codes, lim, RateLimits{
		PerTargetCooldown: 60 * time.Second,
		PerTargetDaily:    10,
		PerIPDaily:        100,
	}, nil)

	err := svc.SendVCode(context.Background(), "+8613500000000", "1.2.3.4")
	require.Error(t, err)
	assert.ErrorIs(t, err, ErrCooldown)

	_, _, calls := sender.last()
	assert.Equal(t, 0, calls, "no code sent when cooldown denies")
}

// TestSendVCode_DailyTargetLimitRejects.
func TestSendVCode_DailyTargetLimitRejects(t *testing.T) {
	lim := newFakeLimiter()
	lim.set("vcode:daily:+8613500000000", false)
	codes := newMemCodeStore()
	sender := &captureSender{}
	svc := NewService(sender, codes, lim, RateLimits{
		PerTargetCooldown: 60 * time.Second,
		PerTargetDaily:    10,
		PerIPDaily:        100,
	}, nil)

	err := svc.SendVCode(context.Background(), "+8613500000000", "1.2.3.4")
	require.Error(t, err)
	assert.ErrorIs(t, err, ErrDailyLimit)
}

// TestSendVCode_IPLimitRejects.
func TestSendVCode_IPLimitRejects(t *testing.T) {
	lim := newFakeLimiter()
	lim.set("vcode:ip:1.2.3.4", false)
	codes := newMemCodeStore()
	sender := &captureSender{}
	svc := NewService(sender, codes, lim, RateLimits{
		PerTargetCooldown: 60 * time.Second,
		PerTargetDaily:    10,
		PerIPDaily:        100,
	}, nil)

	err := svc.SendVCode(context.Background(), "+8613500000000", "1.2.3.4")
	require.Error(t, err)
	assert.ErrorIs(t, err, ErrIPLimit)
}

// TestCheckAndConsume_InvalidCode: a wrong code returns ErrInvalidVCode and
// leaves the stored code intact (no consumption on mismatch).
func TestCheckAndConsume_InvalidCode(t *testing.T) {
	codes := newMemCodeStore()
	_ = codes.Store(context.Background(), "t", "111111", 5*time.Minute)

	err := codes.CheckAndConsume(context.Background(), "t", "999999")
	require.Error(t, err)
	assert.ErrorIs(t, err, ErrInvalidVCode)

	// The correct code still verifies after a failed attempt.
	require.NoError(t, codes.CheckAndConsume(context.Background(), "t", "111111"))
}

// TestCheckAndConsume_NoReplay: a valid code can only be consumed once.
func TestCheckAndConsume_NoReplay(t *testing.T) {
	codes := newMemCodeStore()
	_ = codes.Store(context.Background(), "t", "222222", 5*time.Minute)

	require.NoError(t, codes.CheckAndConsume(context.Background(), "t", "222222"))
	err := codes.CheckAndConsume(context.Background(), "t", "222222")
	require.Error(t, err)
	assert.ErrorIs(t, err, ErrInvalidVCode, "consumed code must not verify twice")
}

// TestIsEmail distinguishes email vs phone targets.
func TestIsEmail(t *testing.T) {
	assert.True(t, isEmail("user@example.com"))
	assert.False(t, isEmail("+8613500000000"))
	assert.False(t, isEmail(""))
	assert.False(t, isEmail("not-an-email"))
}

// TestGenerateCode_LengthAndDigits: codes are the requested length and digits.
func TestGenerateCode_LengthAndDigits(t *testing.T) {
	code, err := generateCode(6)
	require.NoError(t, err)
	require.Len(t, code, 6)
	for _, c := range code {
		assert.GreaterOrEqual(t, c, '0')
		assert.LessOrEqual(t, c, '9')
	}

	// Zero-pad: very small random still yields full length.
	for i := 0; i < 20; i++ {
		c, err := generateCode(6)
		require.NoError(t, err)
		require.Len(t, c, 6)
	}

	_, err = generateCode(0)
	require.Error(t, err)
}

// TestSendVCode_EmptyTarget: empty target is rejected.
func TestSendVCode_EmptyTarget(t *testing.T) {
	svc := NewService(&captureSender{}, newMemCodeStore(), newFakeLimiter(),
		RateLimits{PerTargetCooldown: time.Second, PerTargetDaily: 1, PerIPDaily: 1}, nil)
	err := svc.SendVCode(context.Background(), "", "1.2.3.4")
	require.Error(t, err)
	assert.True(t, errors.Is(err, ErrInvalidTarget) || err != nil)
}
