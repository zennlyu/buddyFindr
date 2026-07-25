package chat

import (
	"context"
	"sync"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// fakeRepo is an in-memory Repository for chat service tests.
type fakeRepo struct {
	mu          sync.Mutex
	sent        []*Message          // persisted messages (by insert order)
	byMID       map[string]*Message // lookup by mid
	delivered   map[string]bool     // mid -> delivered flag
	undelivered []*Message          // messages returned by ListUndelivered
	sendMID     int                 // counter for deterministic mids
}

func newFakeRepo() *fakeRepo {
	return &fakeRepo{
		byMID:     map[string]*Message{},
		delivered: map[string]bool{},
	}
}

func (r *fakeRepo) SendMessage(_ context.Context, msg Message) (string, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.sendMID++
	mid := fakeMID(r.sendMID)
	msg.MID = mid
	cp := msg
	r.sent = append(r.sent, &cp)
	r.byMID[mid] = &cp
	r.delivered[mid] = false
	return mid, nil
}

func (r *fakeRepo) GetChatList(_ context.Context, _ int64, _ string, _ int64, _, _ int) ([]*Dialog, int, error) {
	return nil, 0, nil
}

func (r *fakeRepo) GetDialog(_ context.Context, _, _ Participant, _ int64, _ int, _ string) ([]*Message, error) {
	return nil, nil
}

func (r *fakeRepo) ListUndelivered(_ context.Context, _ int64) ([]*Message, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	// Return the currently-undelivered messages (a snapshot).
	var out []*Message
	for _, m := range r.sent {
		if !r.delivered[m.MID] {
			out = append(out, m)
		}
	}
	r.undelivered = out
	return out, nil
}

func (r *fakeRepo) MarkDelivered(_ context.Context, mid string) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.delivered[mid] = true
	return nil
}

// isDelivered is a test helper that reads the delivered flag under lock.
func (r *fakeRepo) isDelivered(mid string) bool {
	r.mu.Lock()
	defer r.mu.Unlock()
	return r.delivered[mid]
}

func fakeMID(n int) string {
	return "fake-mid-" + itoa(n)
}

// itoa converts a non-negative int to its decimal string without strconv (to
// keep the test helper free of extra imports).
func itoa(n int) string {
	if n == 0 {
		return "0"
	}
	var buf [20]byte
	i := len(buf)
	for n > 0 {
		i--
		buf[i] = byte('0' + n%10)
		n /= 10
	}
	return string(buf[i:])
}

// fakeHub is an in-memory Hub. onlineCount controls how many "devices"
// SendToUser reports as reached, and records the last payload it was handed.
type fakeHub struct {
	mu          sync.Mutex
	onlineCount int // value returned by SendToUser
	lastData    []byte
	deregister  []string
}

func newFakeHub(onlineCount int) *fakeHub {
	return &fakeHub{
		onlineCount: onlineCount,
	}
}

func (h *fakeHub) SendToUser(_ context.Context, _ string, data []byte) int {
	h.mu.Lock()
	defer h.mu.Unlock()
	h.lastData = append([]byte(nil), data...)
	return h.onlineCount
}

func (h *fakeHub) Register(userID string, _ Conn) bool {
	h.mu.Lock()
	defer h.mu.Unlock()
	if userID == "" {
		return false
	}
	return true
}

func (h *fakeHub) Unregister(userID string, _ Conn) {
	h.mu.Lock()
	defer h.mu.Unlock()
	h.deregister = append(h.deregister, userID)
}

// fakeConn is a minimal Conn that captures written payloads.
type fakeConn struct {
	mu      sync.Mutex
	written [][]byte
	closed  bool
}

func (c *fakeConn) Send(_ context.Context, data []byte) error {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.written = append(c.written, append([]byte(nil), data...))
	return nil
}

func (c *fakeConn) Close(_ int, _ string) error {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.closed = true
	return nil
}

func (c *fakeConn) writes() [][]byte {
	c.mu.Lock()
	defer c.mu.Unlock()
	out := make([][]byte, len(c.written))
	for i, w := range c.written {
		out[i] = append([]byte(nil), w...)
	}
	return out
}

// newTestService wires a real chat service with a fake repo + fake hub.
func newTestService(t *testing.T, onlineCount int) (*service, *fakeRepo, *fakeHub) {
	t.Helper()
	repo := newFakeRepo()
	hub := newFakeHub(onlineCount)
	svc := NewService(repo, hub).(*service)
	return svc, repo, hub
}

// TestSendMessage_PersistsAndReturnsMID: SendMessage persists the message to
// the repo and returns a non-empty mid (修复问题20: offline storage path).
func TestSendMessage_PersistsAndReturnsMID(t *testing.T) {
	svc, repo, _ := newTestService(t, 0)
	msg := Message{
		Sender:    Participant{UserID: 1, PetID: 10, Name: "Alice"},
		Recipient: Participant{UserID: 2, PetID: 20, Name: "Bob"},
		MsgType:   "text",
		Msg:       TextPayload{Text: "hello"},
		TS:        1000,
	}

	mid, err := svc.SendMessage(context.Background(), msg)
	require.NoError(t, err)
	assert.NotEmpty(t, mid)

	require.Len(t, repo.sent, 1, "message must be persisted exactly once")
	stored := repo.sent[0]
	assert.Equal(t, mid, stored.MID)
	assert.Equal(t, int64(1), stored.Sender.UserID)
	assert.Equal(t, int64(2), stored.Recipient.UserID)
	assert.Equal(t, "hello", stored.Msg.(TextPayload).Text)
}

// TestSendMessage_RecipientOnline_MarksDelivered: when the hub reports the
// recipient has at least one online device, the message is marked delivered.
func TestSendMessage_RecipientOnline_MarksDelivered(t *testing.T) {
	svc, repo, _ := newTestService(t, 1) // 1 online device
	msg := Message{
		Sender:    Participant{UserID: 1},
		Recipient: Participant{UserID: 2},
		MsgType:   "text",
		Msg:       TextPayload{Text: "hi"},
		TS:        2000,
	}

	mid, err := svc.SendMessage(context.Background(), msg)
	require.NoError(t, err)
	assert.True(t, repo.isDelivered(mid), "online recipient must mark message delivered")
}

// TestSendMessage_RecipientOffline_StaysUndelivered: when the hub reports the
// recipient is offline (0 devices), the message stays delivered=false so the
// next Handshake will push it (修复问题20: 离线消息上线推送).
func TestSendMessage_RecipientOffline_StaysUndelivered(t *testing.T) {
	svc, repo, _ := newTestService(t, 0) // 0 online devices
	msg := Message{
		Sender:    Participant{UserID: 1},
		Recipient: Participant{UserID: 2},
		MsgType:   "text",
		Msg:       TextPayload{Text: "hi"},
		TS:        3000,
	}

	mid, err := svc.SendMessage(context.Background(), msg)
	require.NoError(t, err)
	assert.False(t, repo.isDelivered(mid), "offline recipient must leave message undelivered")
}

// TestHandshake_PushesUndeliveredThenMarksDelivered: on connect, the service
// lists undelivered messages, pushes them to the conn via the hub, and marks
// each as delivered once the hub confirms delivery.
func TestHandshake_PushesUndeliveredThenMarksDelivered(t *testing.T) {
	svc, repo, hub := newTestService(t, 1) // hub reports 1 online device
	repo.mu.Lock()
	// Seed two undelivered messages addressed to user 2.
	m1 := &Message{MID: "seed-1", Sender: Participant{UserID: 1}, Recipient: Participant{UserID: 2}, MsgType: "text", Msg: TextPayload{Text: "a"}, TS: 100}
	m2 := &Message{MID: "seed-2", Sender: Participant{UserID: 3}, Recipient: Participant{UserID: 2}, MsgType: "text", Msg: TextPayload{Text: "b"}, TS: 200}
	repo.sent = append(repo.sent, m1, m2)
	repo.byMID[m1.MID] = m1
	repo.byMID[m2.MID] = m2
	repo.delivered[m1.MID] = false
	repo.delivered[m2.MID] = false
	repo.mu.Unlock()

	conn := &fakeConn{}
	require.NoError(t, svc.Handshake(context.Background(), "2", conn))

	// The hub should have received a push_msg envelope for both messages.
	hub.mu.Lock()
	assert.NotEmpty(t, hub.lastData, "hub must receive a push_msg payload")
	hub.mu.Unlock()

	// Both seeded messages must now be marked delivered.
	assert.True(t, repo.isDelivered("seed-1"), "seed-1 must be marked delivered after handshake")
	assert.True(t, repo.isDelivered("seed-2"), "seed-2 must be marked delivered after handshake")
}

// TestHandshake_RejectsEmptyUserID: a handshake with no userID is rejected
// with ErrUnauthorized.
func TestHandshake_RejectsEmptyUserID(t *testing.T) {
	svc, _, _ := newTestService(t, 1)
	conn := &fakeConn{}
	err := svc.Handshake(context.Background(), "", conn)
	require.Error(t, err)
	assert.ErrorIs(t, err, ErrUnauthorized)
}

// TestDisconnect_UnregistersConn: Disconnect hands the deregister call to the
// hub (multi-device safe — 修复问题20).
func TestDisconnect_UnregistersConn(t *testing.T) {
	svc, _, hub := newTestService(t, 1)
	conn := &fakeConn{}
	svc.Disconnect("42", conn)
	hub.mu.Lock()
	defer hub.mu.Unlock()
	require.Len(t, hub.deregister, 1)
	assert.Equal(t, "42", hub.deregister[0])
}
