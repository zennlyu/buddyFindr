package api

import (
	"net/http"
	"testing"
)

// ============================================================================
// Section 二. 设备管理 — API.md §二 (endpoints 1-9)
//
// All routes are authenticated and enforce collar ownership: the caller
// must own the collar before mutating it (修复问题1).
// ============================================================================

// ---- 1. POST /v1/collar (bind) ----

func TestBindCollar_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("bind@example.com", "", "")
	body := map[string]interface{}{
		"cid": "collar-001", "userid": itoa(u.ID), "pet_id": "5001",
	}
	resp, b := h.DoSigned(t, http.MethodPost, "/v1/collar", body, u.ID)
	var data struct {
		CID string `json:"cid"`
	}
	h.MustOK(t, resp, b, &data)
	if data.CID != "collar-001" {
		t.Fatalf("expected cid=collar-001, got %q; body=%s", data.CID, b)
	}
}

// ---- 2. PUT /v1/collar/{cid}/mode ----

func TestSetCollarMode_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("mode@example.com", "", "")
	h.DeviceRepo.SeedCollar("collar-002", u.ID, "5002")
	body := map[string]int{"mode": 1}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/collar/collar-002/mode", body, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

func TestSetCollarMode_RejectsNonOwner(t *testing.T) {
	h := New(t)
	defer h.Close()
	u1 := h.AuthRepo.SeedUser("mode-o@example.com", "", "")
	u2 := h.AuthRepo.SeedUser("mode-x@example.com", "", "")
	h.DeviceRepo.SeedCollar("collar-003", u1.ID, "5003")
	body := map[string]int{"mode": 2}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/collar/collar-003/mode", body, u2.ID)
	h.MustError(t, http.StatusForbidden, "FORBIDDEN", resp, b)
}

func TestSetCollarMode_RejectsInvalidMode(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("mode-v@example.com", "", "")
	h.DeviceRepo.SeedCollar("collar-004", u.ID, "5004")
	body := map[string]int{"mode": 9} // validator: oneof=0 1 2
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/collar/collar-004/mode", body, u.ID)
	if resp.StatusCode != http.StatusBadRequest {
		t.Fatalf("expected 400 for invalid mode, got %d; body=%s", resp.StatusCode, b)
	}
}

// ---- 3. PUT /v1/collar/{cid}/visible ----

func TestSetCollarVisible_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("vis@example.com", "", "")
	h.DeviceRepo.SeedCollar("collar-005", u.ID, "5005")
	body := map[string]int{"visible": 0}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/collar/collar-005/visible", body, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

func TestSetCollarVisible_RejectsNonOwner(t *testing.T) {
	h := New(t)
	defer h.Close()
	u1 := h.AuthRepo.SeedUser("vis-o@example.com", "", "")
	u2 := h.AuthRepo.SeedUser("vis-x@example.com", "", "")
	h.DeviceRepo.SeedCollar("collar-006", u1.ID, "5006")
	body := map[string]int{"visible": 1}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/collar/collar-006/visible", body, u2.ID)
	h.MustError(t, http.StatusForbidden, "FORBIDDEN", resp, b)
}

// ---- 4. PUT /v1/collar/{cid}/snapshot ----

func TestCollarSnapshot_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("snap@example.com", "", "")
	h.DeviceRepo.SeedCollar("collar-007", u.ID, "5007")
	body := map[string]int{"type": 1, "flash": 2}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/collar/collar-007/snapshot", body, u.ID)
	var data struct {
		PicID string `json:"pic_id"`
	}
	h.MustOK(t, resp, b, &data)
	if data.PicID == "" {
		t.Fatalf("expected non-empty pic_id; body=%s", b)
	}
}

func TestCollarSnapshot_RejectsNonOwner(t *testing.T) {
	h := New(t)
	defer h.Close()
	u1 := h.AuthRepo.SeedUser("snap-o@example.com", "", "")
	u2 := h.AuthRepo.SeedUser("snap-x@example.com", "", "")
	h.DeviceRepo.SeedCollar("collar-008", u1.ID, "5008")
	body := map[string]int{"type": 0, "flash": 0}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/collar/collar-008/snapshot", body, u2.ID)
	h.MustError(t, http.StatusForbidden, "FORBIDDEN", resp, b)
}

// ---- 5. PUT /v1/collar/{cid}/buzz ----

func TestCollarBuzz_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("buzz@example.com", "", "")
	h.DeviceRepo.SeedCollar("collar-009", u.ID, "5009")
	body := map[string]int{"open": 1}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/collar/collar-009/buzz", body, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

func TestCollarBuzz_RejectsNonOwner(t *testing.T) {
	h := New(t)
	defer h.Close()
	u1 := h.AuthRepo.SeedUser("buzz-o@example.com", "", "")
	u2 := h.AuthRepo.SeedUser("buzz-x@example.com", "", "")
	h.DeviceRepo.SeedCollar("collar-010", u1.ID, "5010")
	body := map[string]int{"open": 0}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/collar/collar-010/buzz", body, u2.ID)
	h.MustError(t, http.StatusForbidden, "FORBIDDEN", resp, b)
}

// ---- 6. PUT /v1/collar/{cid}/hotspot ----

func TestCollarHotspot_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("hs@example.com", "", "")
	h.DeviceRepo.SeedCollar("collar-011", u.ID, "5011")
	body := map[string]interface{}{
		"type": 1,
		"hotspots": []map[string]string{
			{"name": "home", "ssid": "home-ssid", "pwd": "home-pwd"},
		},
	}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/collar/collar-011/hotspot", body, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

func TestCollarHotspot_RejectsNonOwner(t *testing.T) {
	h := New(t)
	defer h.Close()
	u1 := h.AuthRepo.SeedUser("hs-o@example.com", "", "")
	u2 := h.AuthRepo.SeedUser("hs-x@example.com", "", "")
	h.DeviceRepo.SeedCollar("collar-012", u1.ID, "5012")
	body := map[string]interface{}{
		"type": 2,
		"hotspots": []map[string]string{
			{"name": "x", "ssid": "x-ssid", "pwd": "x-pwd"},
		},
	}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/collar/collar-012/hotspot", body, u2.ID)
	h.MustError(t, http.StatusForbidden, "FORBIDDEN", resp, b)
}

// ---- 7. PUT /v1/collar/{cid}/battery ----

func TestCollarBattery_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("bat@example.com", "", "")
	h.DeviceRepo.SeedCollar("collar-013", u.ID, "5013")
	body := map[string]int{"battery": 85}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/collar/collar-013/battery", body, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

func TestCollarBattery_RejectsOutOfRange(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("bat-v@example.com", "", "")
	h.DeviceRepo.SeedCollar("collar-014", u.ID, "5014")
	body := map[string]int{"battery": 150} // validator: min=0,max=100
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/collar/collar-014/battery", body, u.ID)
	if resp.StatusCode != http.StatusBadRequest {
		t.Fatalf("expected 400 for battery>100, got %d; body=%s", resp.StatusCode, b)
	}
}

// ---- 8. PUT /v1/collar/{cid}/reset ----

func TestCollarReset_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("reset@example.com", "", "")
	h.DeviceRepo.SeedCollar("collar-015", u.ID, "5015")
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/collar/collar-015/reset", map[string]interface{}{}, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

func TestCollarReset_RejectsNonOwner(t *testing.T) {
	h := New(t)
	defer h.Close()
	u1 := h.AuthRepo.SeedUser("reset-o@example.com", "", "")
	u2 := h.AuthRepo.SeedUser("reset-x@example.com", "", "")
	h.DeviceRepo.SeedCollar("collar-016", u1.ID, "5016")
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/collar/collar-016/reset", map[string]interface{}{}, u2.ID)
	h.MustError(t, http.StatusForbidden, "FORBIDDEN", resp, b)
}

// ---- 9. DELETE /v1/collar/{cid}?vcode=... ----

func TestUnbindCollar_RequiresVCode(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("unbind@example.com", "", "")
	h.UserRepo.SeedProfile(u.ID, "unbind", "unbind@example.com")
	h.DeviceRepo.SeedCollar("collar-017", u.ID, "5017")
	// No vcode → should be rejected.
	resp, b := h.DoSigned(t, http.MethodDelete, "/v1/collar/collar-017", nil, u.ID)
	if resp.StatusCode != http.StatusBadRequest && resp.StatusCode != http.StatusUnauthorized {
		t.Fatalf("expected 400 or 401 for missing vcode, got %d; body=%s", resp.StatusCode, b)
	}
}

func TestUnbindCollar_WithValidVCode(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("unbind2@example.com", "", "")
	h.UserRepo.SeedProfile(u.ID, "unbind2", "unbind2@example.com")
	h.DeviceRepo.SeedCollar("collar-018", u.ID, "5018")
	h.VCode.SeedVCode("unbind2@example.com", "999999")
	resp, b := h.DoSigned(t, http.MethodDelete, "/v1/collar/collar-018?vcode=999999", nil, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

func TestUnbindCollar_RejectsNonOwner(t *testing.T) {
	h := New(t)
	defer h.Close()
	u1 := h.AuthRepo.SeedUser("ub-o@example.com", "", "")
	u2 := h.AuthRepo.SeedUser("ub-x@example.com", "", "")
	h.UserRepo.SeedProfile(u2.ID, "ub-x", "ub-x@example.com")
	h.DeviceRepo.SeedCollar("collar-019", u1.ID, "5019")
	h.VCode.SeedVCode("ub-x@example.com", "888888")
	resp, b := h.DoSigned(t, http.MethodDelete, "/v1/collar/collar-019?vcode=888888", nil, u2.ID)
	h.MustError(t, http.StatusForbidden, "FORBIDDEN", resp, b)
}
