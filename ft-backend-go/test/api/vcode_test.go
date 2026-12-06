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

func TestCheckPhone(t *testing.T) {
	h := New(t)
	defer h.Close()
	h.AuthRepo.SeedUser("", "+8613800000000", "")

	taken, b := h.DoPublic(t, http.MethodPost, "/v1/check_phone",
		map[string]string{"zone": "+86", "phone": "13800000000", "pid": "pid-1"})
	h.MustError(t, http.StatusBadRequest, "PHONE_EXISTS", taken, b)

	free, b := h.DoPublic(t, http.MethodPost, "/v1/check_phone",
		map[string]string{"zone": "+86", "phone": "13900000000", "pid": "pid-1"})
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, free, b, &data)
	if !data.OK {
		t.Fatalf("expected ok=true; body=%s", b)
	}
}

func TestSetLostStatus_TogglesOwnerRecord(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("toggle@example.com", "", "")
	h.LostPetRepo.SeedLost(7001, u.ID, 0, 0)

	resp, b := h.DoSigned(t, http.MethodPut, "/v1/lost/7001/is_lost",
		map[string]int{"is_lost": 0}, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
	if h.LostPetRepo.byPetID[7001].Status != "RETURNED" {
		t.Fatalf("status = %q, want RETURNED", h.LostPetRepo.byPetID[7001].Status)
	}

	resp, b = h.DoSigned(t, http.MethodPut, "/v1/lost/7001/is_lost",
		map[string]int{"is_lost": 1}, u.ID)
	h.MustOK(t, resp, b, &data)
	if h.LostPetRepo.byPetID[7001].Status != "LOST" {
		t.Fatalf("status = %q, want LOST", h.LostPetRepo.byPetID[7001].Status)
	}
}
