package notify

import (
	"context"
	"encoding/json"
	"sync"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// fakeRepo is an in-memory Repository for notify service tests.
type fakeRepo struct {
	mu       sync.Mutex              // guards all fields below
	saved    []*savedPush            // persisted messages in insert order
	byPID    map[string][]*savedPush // pid -> messages
	listPage int                     // captured page for assertions
	listSize int                     // captured size for assertions
	listOut  []*PushMessage          // value returned by ListPushMessages
}

type savedPush struct {
	pid string
	uid int64
	msg PushMessage
	ts  int64
}

func newFakeRepo() *fakeRepo {
	return &fakeRepo{byPID: map[string][]*savedPush{}}
}

func (r *fakeRepo) SavePushMessage(_ context.Context, pid string, userID int64, msg PushMessage, ts int64) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	s := &savedPush{pid: pid, uid: userID, msg: msg, ts: ts}
	r.saved = append(r.saved, s)
	r.byPID[pid] = append(r.byPID[pid], s)
	return nil
}

func (r *fakeRepo) ListPushMessages(_ context.Context, pid string, page, size int) ([]*PushMessage, error) {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.listPage = page
	r.listSize = size
	// Build the result from saved messages for this pid, newest first.
	saved := r.byPID[pid]
	out := make([]*PushMessage, 0, len(saved))
	for i := len(saved) - 1; i >= 0; i-- {
		m := saved[i].msg
		out = append(out, &m)
	}
	r.listOut = out
	return out, nil
}

// fakeFCM records the last Send call.
type fakeFCM struct {
	mu       sync.Mutex
	calls    int
	lastTok  string
	lastMsg  PushMessage
	failWith error
}

func (f *fakeFCM) Send(_ context.Context, fcmToken string, msg PushMessage) error {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.calls++
	f.lastTok = fcmToken
	f.lastMsg = msg
	return f.failWith
}

// fakeHub records SendToUser calls and reports onlineCount devices reached.
type fakeHub struct {
	mu          sync.Mutex
	registered  map[string]bool
	onlineCount int
	lastUserID  string
	lastData    []byte
	deregister  []string
}

func newFakeHub(onlineCount int) *fakeHub {
	return &fakeHub{registered: map[string]bool{}, onlineCount: onlineCount}
}

func (h *fakeHub) SendToUser(_ context.Context, userID string, data []byte) int {
	h.mu.Lock()
	defer h.mu.Unlock()
	h.lastUserID = userID
	h.lastData = append([]byte(nil), data...)
	return h.onlineCount
}

func (h *fakeHub) Register(userID string, _ Conn) bool {
	h.mu.Lock()
	defer h.mu.Unlock()
	if userID == "" {
		return false
	}
	h.registered[userID] = true
	return true
}

func (h *fakeHub) Unregister(userID string, _ Conn) {
	h.mu.Lock()
	defer h.mu.Unlock()
	h.deregister = append(h.deregister, userID)
}

// fakeConn is a minimal Conn capturing writes (used by Handshake tests).
type fakeConn struct{}

func (fakeConn) Send(_ context.Context, _ []byte) error { return nil }
func (fakeConn) Close(_ int, _ string) error             { return nil }

// newTestService wires a real notify service with a fake repo + FCM + hub.
func newTestService(t *testing.T, onlineCount int) (*service, *fakeRepo, *fakeFCM, *fakeHub) {
	t.Helper()
	repo := newFakeRepo()
	fcm := &fakeFCM{}
	hub := newFakeHub(onlineCount)
	svc := NewService(repo, fcm, hub).(*service)
	return svc, repo, fcm, hub
}

// TestSendOfficial_PersistsAndCallsFCM: SendOfficial persists the push message
// to the repo and attempts FCM delivery.
func TestSendOfficial_PersistsAndCallsFCM(t *testing.T) {
	svc, repo, fcm, _ := newTestService(t, 0)
	msg := PushMessage{Title: "Welcome", Text: "Hello from FurTrax", ImageURL: "https://x/y.png"}

	err := svc.SendOfficial(context.Background(), "fcm-token-1", "device-pid-1", 42, msg)
	require.NoError(t, err)

	// Persisted exactly once with the right fields.
	repo.mu.Lock()
	require.Len(t, repo.saved, 1, "push message must be persisted")
	s := repo.saved[0]
	repo.mu.Unlock()
	assert.Equal(t, "device-pid-1", s.pid)
	assert.Equal(t, int64(42), s.uid)
	assert.Equal(t, "Welcome", s.msg.Title)
	assert.Equal(t, "Hello from FurTrax", s.msg.Text)
	assert.Equal(t, "https://x/y.png", s.msg.ImageURL)
	assert.Greater(t, s.ts, int64(0), "ts must be set to a millisecond timestamp")

	// FCM was called once with the token + message.
	fcm.mu.Lock()
	defer fcm.mu.Unlock()
	assert.Equal(t, 1, fcm.calls, "FCM must be invoked once")
	assert.Equal(t, "fcm-token-1", fcm.lastTok)
	assert.Equal(t, "Welcome", fcm.lastMsg.Title)
}

// TestSendOfficial_PersistsEvenIfFCMFails: persistence happens before the FCM
// attempt, so an FCM failure must not lose the message.
func TestSendOfficial_PersistsEvenIfFCMFails(t *testing.T) {
	svc, repo, fcm, _ := newTestService(t, 0)
	fcm.failWith = assert.AnError // FCM will return an error
	msg := PushMessage{Title: "retry", Text: "later"}

	// SendOfficial swallows the FCM error (it best-efforts delivery), so no
	// error should surface to the caller.
	err := svc.SendOfficial(context.Background(), "tok", "pid", 7, msg)
	require.NoError(t, err, "FCM failure must not propagate; message is already persisted")

	repo.mu.Lock()
	defer repo.mu.Unlock()
	require.Len(t, repo.saved, 1, "message must still be persisted when FCM fails")
}

// TestPushToDevice_SendsEventJSON: PushToDevice marshals the DeviceEvent and
// hands it to the hub via SendToUser targeting the right userID.
func TestPushToDevice_SendsEventJSON(t *testing.T) {
	svc, _, _, hub := newTestService(t, 1) // hub reports 1 online device
	event := DeviceEvent{CID: "collar-1", Seq: 9, Cmd: 3, Code: 0, Msg: "online"}

	err := svc.PushToDevice(context.Background(), "77", event)
	require.NoError(t, err)

	hub.mu.Lock()
	defer hub.mu.Unlock()
	require.NotEmpty(t, hub.lastData, "hub must receive the event payload")
	assert.Equal(t, "77", hub.lastUserID)

	// The payload is a JSON envelope {cmd:"push_msg", data:{...event}}.
	var env map[string]json.RawMessage
	require.NoError(t, json.Unmarshal(hub.lastData, &env))
	assert.Contains(t, env, "cmd")
	assert.Contains(t, env, "data")
	var cmd string
	require.NoError(t, json.Unmarshal(env["cmd"], &cmd))
	assert.Equal(t, "push_msg", cmd)
	var got DeviceEvent
	require.NoError(t, json.Unmarshal(env["data"], &got))
	assert.Equal(t, event, got)
}

// TestListPushMessages_DelegatesToRepo: the service delegates ListPushMessages
// to the repository with the given pid/page/size.
func TestListPushMessages_DelegatesToRepo(t *testing.T) {
	svc, repo, _, _ := newTestService(t, 0)
	// Seed two messages for pid "p1".
	_ = svc.SendOfficial(context.Background(), "tok", "p1", 1, PushMessage{Title: "a"})
	_ = svc.SendOfficial(context.Background(), "tok", "p1", 1, PushMessage{Title: "b"})

	list, err := svc.ListPushMessages(context.Background(), "p1", 1, 10)
	require.NoError(t, err)
	require.Len(t, list, 2, "both persisted messages must be returned")

	repo.mu.Lock()
	defer repo.mu.Unlock()
	assert.Equal(t, 1, repo.listPage, "page must be forwarded to repo")
	assert.Equal(t, 10, repo.listSize, "size must be forwarded to repo")
}

// TestHandshake_RejectsEmptyUserID: a handshake with no userID is rejected
// with ErrUnauthorized (修复问题5: token via header, not URL).
func TestHandshake_RejectsEmptyUserID(t *testing.T) {
	svc, _, _, _ := newTestService(t, 1)
	err := svc.Handshake(context.Background(), "", fakeConn{})
	require.Error(t, err)
	assert.ErrorIs(t, err, ErrUnauthorized)
}

// TestHandshake_RegistersConn: a valid userID registers the connection.
func TestHandshake_RegistersConn(t *testing.T) {
	svc, _, _, hub := newTestService(t, 1)
	require.NoError(t, svc.Handshake(context.Background(), "99", fakeConn{}))
	hub.mu.Lock()
	defer hub.mu.Unlock()
	assert.True(t, hub.registered["99"], "conn must be registered")
}

// TestDisconnect_UnregistersConn: Disconnect hands the deregister to the hub.
func TestDisconnect_UnregistersConn(t *testing.T) {
	svc, _, _, hub := newTestService(t, 1)
	svc.Disconnect("5", fakeConn{})
	hub.mu.Lock()
	defer hub.mu.Unlock()
	require.Len(t, hub.deregister, 1)
	assert.Equal(t, "5", hub.deregister[0])
}
