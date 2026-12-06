package api

import (
	"net/http"
	"testing"
)

func TestSendVCode_Detach_UsesAuthenticatedContact(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("detach-code@example.com", "", "")
	h.UserRepo.SeedProfile(u.ID, "detach", "detach-code@example.com")

	resp, b := h.DoSigned(t, http.MethodPost, "/v1/vcode/detach",
		map[string]string{"cid": "collar-1", "pid": "pid-1"}, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
	if !data.OK {
		t.Fatalf("expected ok=true; body=%s", b)
	}
}

func TestSendVCode_RequiresAuth(t *testing.T) {
	h := New(t)
	defer h.Close()
	resp, err := h.Do(http.MethodPost, "/v1/vcode/detach", nil)
	if err != nil {
		t.Fatal(err)
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusUnauthorized {
		t.Fatalf("status = %d, want 401", resp.StatusCode)
	}
}
