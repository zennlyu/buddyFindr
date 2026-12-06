package api

import (
	"context"
	"encoding/json"
	"net/http"
	"testing"

	"github.com/FurTrax/ft-backend-go/internal/notify"
)

// ============================================================================
// Section 五. 消息推送 — API.md §五
//   1. Official FCM push (service-layer — triggered internally)
//   2. GET /v1/push_msg/{pid}?page=1&size=10
//
// Section 六. 设备消息通知 (WebSocket) — API.md §六
//   1. WS /v1/notify/ws
//   2. handshake
//   3. push_msg (server → device)
//
// The notify WS endpoint is tested at the route level (rejects
// unauthenticated requests). The full WS handshake + push delivery is
// covered by internal/notify/service_test.go (7 tests).
// ============================================================================

// ---- 五.2. GET /v1/push_msg/{pid} ----

func TestListPushMessages_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("push@example.com", "", "")
	// Seed push messages via the service.
	h.NotifySvc.SendOfficial(context.Background(), "fcm-token-1", "pid-1", u.ID, pushMsg("title1", "text1"))
	h.NotifySvc.SendOfficial(context.Background(), "fcm-token-2", "pid-1", u.ID, pushMsg("title2", "text2"))

	resp, b := h.DoSigned(t, http.MethodGet, "/v1/push_msg/pid-1?page=1&size=10", nil, u.ID)
	if resp.StatusCode != http.StatusOK {
		t.Fatalf("expected 200, got %d; body=%s", resp.StatusCode, b)
	}
	var env struct {
		Code int `json:"code"`
		Data struct {
			List []struct {
				Title string `json:"title"`
				Text  string `json:"text"`
			} `json:"list"`
		} `json:"data"`
	}
	if err := json.Unmarshal(b, &env); err != nil {
		t.Fatalf("decode push_msg response: %v\nbody=%s", err, b)
	}
	if env.Code != 0 {
		t.Fatalf("expected code=0, got %d; body=%s", env.Code, b)
	}
	if len(env.Data.List) < 2 {
		t.Fatalf("expected at least 2 push messages, got %d; body=%s", len(env.Data.List), b)
	}
}

func TestListPushMessages_Pagination(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("push-page@example.com", "", "")
	for i := 0; i < 5; i++ {
		h.NotifySvc.SendOfficial(context.Background(), "fcm-t", "pid-page", u.ID, pushMsg("t", "x"))
	}
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/push_msg/pid-page?page=1&size=2", nil, u.ID)
	var env struct {
		Data struct {
			List []interface{} `json:"list"`
		} `json:"data"`
	}
	if resp.StatusCode != http.StatusOK {
		t.Fatalf("expected 200, got %d; body=%s", resp.StatusCode, b)
	}
	if err := json.Unmarshal(b, &env); err != nil {
		t.Fatalf("decode: %v; body=%s", err, b)
	}
	if len(env.Data.List) > 2 {
		t.Fatalf("expected at most 2 messages (size=2), got %d; body=%s", len(env.Data.List), b)
	}
}

func TestListPushMessages_Empty(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("push-empty@example.com", "", "")
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/push_msg/nonexistent-pid", nil, u.ID)
	var env struct {
		Data struct {
			List []interface{} `json:"list"`
		} `json:"data"`
	}
	if resp.StatusCode != http.StatusOK {
		t.Fatalf("expected 200, got %d; body=%s", resp.StatusCode, b)
	}
	if err := json.Unmarshal(b, &env); err != nil {
		t.Fatalf("decode: %v; body=%s", err, b)
	}
	if len(env.Data.List) != 0 {
		t.Fatalf("expected 0 messages for unknown pid, got %d; body=%s", len(env.Data.List), b)
	}
}

// ---- 六.1. WS /v1/notify/ws — route exists and requires auth ----

func TestNotifyWS_RejectsMissingToken(t *testing.T) {
	h := New(t)
	defer h.Close()
	// The WS route is behind AuthMiddleware; without a Bearer token the
	// middleware returns 401 before the WS upgrade.
	resp, _ := h.Do(http.MethodGet, "/v1/notify/ws", nil)
	if resp.StatusCode != http.StatusUnauthorized {
		t.Fatalf("expected 401 for unauthenticated WS, got %d", resp.StatusCode)
	}
}

// ---- 六.2. WS /v1/chat/ws — route exists and requires auth ----

func TestChatWS_RejectsMissingToken(t *testing.T) {
	h := New(t)
	defer h.Close()
	resp, _ := h.Do(http.MethodGet, "/v1/chat/ws", nil)
	if resp.StatusCode != http.StatusUnauthorized {
		t.Fatalf("expected 401 for unauthenticated WS, got %d", resp.StatusCode)
	}
}

// ---- Cross-cutting: Health endpoint ----

func TestHealthCheck(t *testing.T) {
	h := New(t)
	defer h.Close()
	resp, b := h.DoPublic(t, http.MethodGet, "/healthz", nil)
	var data struct {
		Status string `json:"status"`
	}
	h.MustOK(t, resp, b, &data)
	if data.Status != "ok" {
		t.Fatalf("expected status=ok, got %q; body=%s", data.Status, b)
	}
}

// pushMsg is a small helper to build a notify.PushMessage for tests.
func pushMsg(title, text string) notify.PushMessage {
	return notify.PushMessage{Title: title, Text: text}
}
