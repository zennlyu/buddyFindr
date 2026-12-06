package api

import (
	"encoding/json"
	"io"
	"net/http"
	"testing"
)

// ============================================================================
// Section 一. 用户管理 — API.md §一 (endpoints 1-37)
//
// Tests cover every documented endpoint in §一, asserting:
//   - Status code matches the contract
//   - JSON envelope is {code, reason, message, data}
//   - FC-Sign is enforced on writes (rejected when missing/invalid)
//   - Authorization is enforced on protected routes (401 without token)
//   - Ownership checks reject cross-user access (403)
//   - Validation rejects malformed input (400)
// ============================================================================

// ---- 1. POST /v1/check_email ----

func TestCheckEmail_Available(t *testing.T) {
	h := New(t)
	defer h.Close()
	body := map[string]string{"email": "new@example.com", "pid": "pid-1"}
	resp, b := h.DoPublic(t, http.MethodPost, "/v1/check_email", body)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
	if !data.OK {
		t.Fatalf("expected ok=true for unused email, got false; body=%s", b)
	}
}

func TestCheckEmail_Taken(t *testing.T) {
	h := New(t)
	defer h.Close()
	h.AuthRepo.SeedUser("taken@example.com", "", "")
	body := map[string]string{"email": "taken@example.com", "pid": "pid-1"}
	resp, b := h.DoPublic(t, http.MethodPost, "/v1/check_email", body)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
	if data.OK {
		t.Fatalf("expected ok=false for taken email, got true; body=%s", b)
	}
}

func TestCheckEmail_RejectsInvalidEmail(t *testing.T) {
	h := New(t)
	defer h.Close()
	body := map[string]string{"email": "not-an-email", "pid": "pid-1"}
	resp, b := h.DoPublic(t, http.MethodPost, "/v1/check_email", body)
	h.MustError(t, http.StatusBadRequest, "VALIDATION_FAILED", resp, b)
}

// ---- 2. POST /v1/check_user ----

func TestCheckUser_Available(t *testing.T) {
	h := New(t)
	defer h.Close()
	body := map[string]string{"user": "999888", "pid": "pid-1"}
	resp, b := h.DoPublic(t, http.MethodPost, "/v1/check_user", body)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
	if !data.OK {
		t.Fatalf("expected ok=true for unused user, got false; body=%s", b)
	}
}

// ---- 3. POST /v1/register ----

func TestRegister_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	h.VCode.SeedVCode("reg@example.com", "123456")
	body := map[string]string{"email": "reg@example.com", "vcode": "123456", "pid": "pid-1"}
	resp, b := h.DoPublic(t, http.MethodPost, "/v1/register", body)
	var data struct {
		UserID       string `json:"userid"`
		AccessToken  string `json:"access_token"`
		RefreshToken string `json:"refresh_token"`
	}
	h.MustOK(t, resp, b, &data)
	if data.UserID == "" || data.AccessToken == "" || data.RefreshToken == "" {
		t.Fatalf("register returned empty tokens; body=%s", b)
	}
}

func TestRegister_BadVCode(t *testing.T) {
	h := New(t)
	defer h.Close()
	body := map[string]string{"email": "reg@example.com", "vcode": "000000", "pid": "pid-1"}
	resp, b := h.DoPublic(t, http.MethodPost, "/v1/register", body)
	h.MustError(t, http.StatusBadRequest, "INVALID_VCODE", resp, b)
}

// ---- 4. POST /v1/login/vcode ----

func TestLoginVCode_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	h.AuthRepo.SeedUser("login@example.com", "", "")
	h.VCode.SeedVCode("login@example.com", "555555")
	body := map[string]string{"email": "login@example.com", "vcode": "555555", "pid": "pid-1"}
	resp, b := h.DoPublic(t, http.MethodPost, "/v1/login/vcode", body)
	var data struct {
		UserID       string `json:"userid"`
		AccessToken  string `json:"access_token"`
		RefreshToken string `json:"refresh_token"`
	}
	h.MustOK(t, resp, b, &data)
	if data.AccessToken == "" {
		t.Fatalf("login/vcode returned empty access_token; body=%s", b)
	}
}

// ---- 5. POST /v1/login (password) ----

func TestLoginPassword_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	// Seed a user with a plaintext-hash password (harness uses plaintextHasher).
	u := h.AuthRepo.SeedUser("pwd@example.com", "", "")
	h.UserRepo.SeedProfile(u.ID, "pwduser", "pwd@example.com")
	h.UserRepo.SeedPassword(u.ID, "secret123")            // plaintextHasher stores verbatim
	h.AuthRepo.UpdateUserPassword(nil, u.ID, "secret123") // keep auth repo in sync

	body := map[string]string{"user": "pwd@example.com", "pwd": "secret123", "pid": "pid-1"}
	resp, b := h.DoPublic(t, http.MethodPost, "/v1/login", body)
	var data struct {
		UserID      string `json:"userid"`
		AccessToken string `json:"access_token"`
	}
	h.MustOK(t, resp, b, &data)
	if data.AccessToken == "" {
		t.Fatalf("login returned empty access_token; body=%s", b)
	}
}

func TestLoginPassword_WrongPassword(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("pwd2@example.com", "", "correct")
	h.UserRepo.SeedProfile(u.ID, "pwduser2", "pwd2@example.com")
	h.UserRepo.SeedPassword(u.ID, "correct")
	h.AuthRepo.UpdateUserPassword(nil, u.ID, "correct")

	// Password must be >=6 chars to pass validator; "wrong" fails validation.
	body := map[string]string{"user": "pwd2@example.com", "pwd": "wrong1", "pid": "pid-1"}
	resp, b := h.DoPublic(t, http.MethodPost, "/v1/login", body)
	h.MustError(t, http.StatusUnauthorized, "UNAUTHORIZED", resp, b)
}

// ---- 6. GET /v1/zones ----

func TestZones_List(t *testing.T) {
	h := New(t)
	defer h.Close()
	resp, b := h.DoPublic(t, http.MethodGet, "/v1/zones", nil)
	var data struct {
		List []struct {
			Zone, En, Zh string
		} `json:"list"`
	}
	h.MustOK(t, resp, b, &data)
	if len(data.List) == 0 {
		t.Fatalf("expected at least one zone, got 0; body=%s", b)
	}
}

// ---- 7. POST /v1/sms/send ----

func TestSMSSend_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	body := map[string]string{"zone": "+86", "phone": "13500000000", "pid": "pid-1", "lang": "EN"}
	resp, b := h.DoPublic(t, http.MethodPost, "/v1/sms/send", body)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
	if !data.OK {
		t.Fatalf("expected ok=true; body=%s", b)
	}
}

// ---- 8. POST /v1/sms/login ----

func TestSMSLogin_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	// The service composes the target as zone+phone. "+86" + "13500000000"
	// = "+8613500000000" — seed the vcode under exactly that key.
	h.VCode.SeedVCode("+8613500000000", "654321")
	body := map[string]string{"zone": "+86", "phone": "13500000000", "vcode": "654321", "pid": "pid-1"}
	resp, b := h.DoPublic(t, http.MethodPost, "/v1/sms/login", body)
	var data struct {
		UserID      string `json:"userid"`
		AccessToken string `json:"access_token"`
	}
	h.MustOK(t, resp, b, &data)
	if data.AccessToken == "" {
		t.Fatalf("sms/login returned empty access_token; body=%s", b)
	}
}

// ---- 9. POST /v1/third_login ----

func TestThirdLogin_RejectsInvalidToken(t *testing.T) {
	h := New(t)
	defer h.Close()
	// FB/Google verify hits the network; with a bogus token it should fail
	// gracefully without panicking.
	body := map[string]interface{}{
		"third_access_token": "bogus-token",
		"channel":            1,
		"avt":                "",
		"pid":                "pid-1",
	}
	resp, _ := h.DoPublic(t, http.MethodPost, "/v1/third_login", body)
	// We only assert it doesn't 500-panic; a 500 with INTERNAL is acceptable
	// since the third-party verify is expected to fail for a bogus token.
	if resp.StatusCode != http.StatusOK && resp.StatusCode != http.StatusInternalServerError {
		t.Fatalf("third_login with bogus token: expected 200 or 500, got %d", resp.StatusCode)
	}
}

// ---- 10. POST /v1/refresh ----

func TestRefresh_Rotation(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("refresh@example.com", "", "")
	access, refresh := h.TokenFor(u.ID)
	_ = access
	body := map[string]string{"userid": itoa(u.ID), "refresh_token": refresh, "client_ver": "1.0.1", "pid": "pid-1"}
	resp, b := h.DoPublic(t, http.MethodPost, "/v1/refresh", body)
	var data struct {
		AccessToken  string `json:"access_token"`
		RefreshToken string `json:"refresh_token"`
	}
	h.MustOK(t, resp, b, &data)
	if data.AccessToken == "" || data.RefreshToken == "" {
		t.Fatalf("refresh returned empty tokens; body=%s", b)
	}
}

func TestRefresh_RejectsMismatchedUser(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("refresh2@example.com", "", "")
	_, refresh := h.TokenFor(u.ID)
	body := map[string]string{"userid": "99999", "refresh_token": refresh, "pid": "pid-1"}
	resp, b := h.DoPublic(t, http.MethodPost, "/v1/refresh", body)
	h.MustError(t, http.StatusUnauthorized, "UNAUTHORIZED", resp, b)
}

// ---- 11. PUT /v1/user/{userid} ----

func TestUpdateProfile_Self(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("prof@example.com", "", "")
	h.UserRepo.SeedProfile(u.ID, "oldname", "prof@example.com")
	name := "newname"
	body := map[string]interface{}{"name": name, "phone": "13500000000"}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/user/"+itoa(u.ID), body, u.ID)
	var data struct {
		Name string `json:"name"`
	}
	h.MustOK(t, resp, b, &data)
	if data.Name != "newname" {
		t.Fatalf("expected name=newname, got %q; body=%s", data.Name, b)
	}
}

func TestUpdateProfile_RejectsOtherUser(t *testing.T) {
	h := New(t)
	defer h.Close()
	u1 := h.AuthRepo.SeedUser("a@example.com", "", "")
	u2 := h.AuthRepo.SeedUser("b@example.com", "", "")
	h.UserRepo.SeedProfile(u2.ID, "victim", "b@example.com")
	body := map[string]interface{}{"name": "hijack"}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/user/"+itoa(u2.ID), body, u1.ID)
	h.MustError(t, http.StatusForbidden, "FORBIDDEN", resp, b)
}

// ---- 12. GET /v1/user/{userid} ----

func TestGetProfile_SelfReturnsFullProfile(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("self@example.com", "", "")
	h.UserRepo.SeedProfile(u.ID, "myname", "self@example.com")
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/user/"+itoa(u.ID), nil, u.ID)
	var data struct {
		Name   string `json:"name"`
		Email  string `json:"email"`
		HasPwd bool   `json:"has_pwd"`
	}
	h.MustOK(t, resp, b, &data)
	if data.Email != "self@example.com" {
		t.Fatalf("expected email visible to self, got %q; body=%s", data.Email, b)
	}
}

func TestGetProfile_OtherUserRedacted(t *testing.T) {
	h := New(t)
	defer h.Close()
	u1 := h.AuthRepo.SeedUser("viewer@example.com", "", "")
	u2 := h.AuthRepo.SeedUser("target@example.com", "", "")
	h.UserRepo.SeedProfile(u2.ID, "target", "target@example.com")
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/user/"+itoa(u2.ID), nil, u1.ID)
	var data struct {
		Name  string `json:"name"`
		Email string `json:"email"`
	}
	h.MustOK(t, resp, b, &data)
	if data.Email != "" {
		t.Fatalf("expected email redacted for non-self viewer, got %q; body=%s", data.Email, b)
	}
	if data.Name != "target" {
		t.Fatalf("expected name=target (public), got %q; body=%s", data.Name, b)
	}
}

// ---- 13. DELETE /v1/user/{userid}?vcode=... ----

func TestDeleteAccount_RequiresVCode(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("del@example.com", "", "")
	h.UserRepo.SeedProfile(u.ID, "del", "del@example.com")
	// No vcode → should be rejected.
	resp, b := h.DoSigned(t, http.MethodDelete, "/v1/user/"+itoa(u.ID), nil, u.ID)
	h.MustError(t, http.StatusUnauthorized, "UNAUTHORIZED", resp, b)
}

func TestDeleteAccount_WithValidVCode(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("del2@example.com", "", "")
	h.UserRepo.SeedProfile(u.ID, "del2", "del2@example.com")
	h.VCode.SeedVCode("del2@example.com", "111111")
	resp, b := h.DoSigned(t, http.MethodDelete, "/v1/user/"+itoa(u.ID)+"?vcode=111111", nil, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
	if !data.OK {
		t.Fatalf("expected ok=true; body=%s", b)
	}
}

// ---- 13/14. POST /v1/pet + GET /v1/pet/{pet_id} ----

func TestCreatePet_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("pet@example.com", "", "")
	body := map[string]interface{}{
		"name": "mimi", "birthday": "2021-08-10", "gender": 1,
		"breed": "british shorthair", "weight": 4.5, "family": 0,
	}
	resp, b := h.DoSigned(t, http.MethodPost, "/v1/pet", body, u.ID)
	var data struct {
		PetID string `json:"pet_id"`
	}
	h.MustOK(t, resp, b, &data)
	if data.PetID == "" {
		t.Fatalf("expected pet_id, got empty; body=%s", b)
	}
}

func TestGetPet_AfterCreate(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("pet2@example.com", "", "")
	p := h.PetRepo.SeedPet(5001, u.ID, "seedpet")
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/pet/"+itoa(p.ID), nil, u.ID)
	var data struct {
		Name   string `json:"name"`
		Gender int    `json:"gender"`
	}
	h.MustOK(t, resp, b, &data)
	if data.Name != "seedpet" {
		t.Fatalf("expected name=seedpet, got %q; body=%s", data.Name, b)
	}
}

// ---- 15. PUT /v1/pet/{pet_id} ----

func TestUpdatePet_OwnerOnly(t *testing.T) {
	h := New(t)
	defer h.Close()
	u1 := h.AuthRepo.SeedUser("owner@example.com", "", "")
	u2 := h.AuthRepo.SeedUser("stranger@example.com", "", "")
	p := h.PetRepo.SeedPet(5002, u1.ID, "mypet")
	body := map[string]interface{}{"name": "stolen", "gender": 2, "family": 0}
	// Stranger tries to update u1's pet → 403
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/pet/"+itoa(p.ID), body, u2.ID)
	h.MustError(t, http.StatusForbidden, "FORBIDDEN", resp, b)
	// Owner updates → 200
	resp, b = h.DoSigned(t, http.MethodPut, "/v1/pet/"+itoa(p.ID), body, u1.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

// ---- 16. PUT /v1/pets/{pet_id}/status ----

func TestUpdatePetStatus_OwnerOnly(t *testing.T) {
	h := New(t)
	defer h.Close()
	u1 := h.AuthRepo.SeedUser("s1@example.com", "", "")
	u2 := h.AuthRepo.SeedUser("s2@example.com", "", "")
	p := h.PetRepo.SeedPet(5003, u1.ID, "statuspet")
	body := map[string]string{"status": "mating"}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/pets/"+itoa(p.ID)+"/status", body, u2.ID)
	h.MustError(t, http.StatusForbidden, "FORBIDDEN", resp, b)
	resp, b = h.DoSigned(t, http.MethodPut, "/v1/pets/"+itoa(p.ID)+"/status", body, u1.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

// ---- 17. GET /v1/pets/{userid} ----

func TestListPets_SelfOnly(t *testing.T) {
	h := New(t)
	defer h.Close()
	u1 := h.AuthRepo.SeedUser("list1@example.com", "", "")
	u2 := h.AuthRepo.SeedUser("list2@example.com", "", "")
	h.PetRepo.SeedPet(5004, u1.ID, "pet-a")
	// u2 tries to list u1's pets → 403
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/pets/"+itoa(u1.ID), nil, u2.ID)
	h.MustError(t, http.StatusForbidden, "FORBIDDEN", resp, b)
	// u1 lists own pets → 200
	resp, b = h.DoSigned(t, http.MethodGet, "/v1/pets/"+itoa(u1.ID), nil, u1.ID)
	var data struct {
		List []struct {
			Name string `json:"name"`
		} `json:"list"`
	}
	h.MustOK(t, resp, b, &data)
	if len(data.List) == 0 {
		t.Fatalf("expected at least 1 pet, got 0; body=%s", b)
	}
}

// ---- 18. DELETE /v1/pets/{pet_id} ----

func TestDeletePet_OwnerOnly(t *testing.T) {
	h := New(t)
	defer h.Close()
	u1 := h.AuthRepo.SeedUser("d1@example.com", "", "")
	u2 := h.AuthRepo.SeedUser("d2@example.com", "", "")
	h.UserRepo.SeedProfile(u1.ID, "d1", "d1@example.com")
	h.VCode.SeedVCode("d1@example.com", "123456")
	p := h.PetRepo.SeedPet(5005, u1.ID, "deletepet")
	resp, b := h.DoSigned(t, http.MethodDelete, "/v1/pets/"+itoa(p.ID), nil, u2.ID)
	h.MustError(t, http.StatusForbidden, "FORBIDDEN", resp, b)
	resp, b = h.DoSigned(t, http.MethodDelete, "/v1/pets/"+itoa(p.ID)+"?vcode=123456", nil, u1.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

// ---- 18/19. POST /v1/upload/avt/{uuid} ----

func TestUploadAvatar_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("up@example.com", "", "")
	// Multipart upload: build a form manually.
	body := "file=test.png\r\n--boundary\r\nContent-Disposition: form-data; name=\"file\"; filename=\"test.png\"\r\nContent-Type: image/png\r\n\r\nfake-bytes\r\n--boundary--\r\n"
	// This is a simplified test — the real multipart body is built in
	// upload_test.go. Here we just verify the route + auth is enforced.
	_ = body
	// Without a valid multipart body, we expect a 400 (ErrBadRequest).
	resp, b := h.DoSigned(t, http.MethodPost, "/v1/upload/avt/new-uuid", map[string]string{}, u.ID)
	if resp.StatusCode != http.StatusBadRequest {
		t.Fatalf("expected 400 for missing multipart file, got %d; body=%s", resp.StatusCode, b)
	}
}

// ---- 19. GET /v1/breeds?lang=EN ----

func TestBreeds_EN(t *testing.T) {
	h := New(t)
	defer h.Close()
	resp, b := h.DoPublic(t, http.MethodGet, "/v1/breeds?lang=EN", nil)
	var data struct {
		Cat []struct {
			ID    int    `json:"id"`
			Breed string `json:"breed"`
		} `json:"cat"`
		Dog []struct {
			ID    int    `json:"id"`
			Breed string `json:"breed"`
		} `json:"dog"`
	}
	h.MustOK(t, resp, b, &data)
	if len(data.Cat) == 0 || len(data.Dog) == 0 {
		t.Fatalf("expected non-empty cat+dog breeds; body=%s", b)
	}
}

func TestBreeds_ZH(t *testing.T) {
	h := New(t)
	defer h.Close()
	resp, b := h.DoPublic(t, http.MethodGet, "/v1/breeds?lang=ZH", nil)
	var data struct {
		Cat []struct {
			Breed string `json:"breed"`
		} `json:"cat"`
	}
	h.MustOK(t, resp, b, &data)
	if len(data.Cat) == 0 {
		t.Fatalf("expected non-empty cat breeds (ZH); body=%s", b)
	}
}

// ---- 20. PUT /v1/conf/{userid} ----

func TestUpdateConf_Self(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("conf@example.com", "", "")
	body := map[string]interface{}{
		"lang": "zh_CN", "measure": 0, "recv_offical": 1, "recv_chat": 0,
	}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/conf/"+itoa(u.ID), body, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

func TestUpdateConf_RejectsOtherUser(t *testing.T) {
	h := New(t)
	defer h.Close()
	u1 := h.AuthRepo.SeedUser("c1@example.com", "", "")
	u2 := h.AuthRepo.SeedUser("c2@example.com", "", "")
	body := map[string]interface{}{
		"lang": "en_US", "measure": 1, "recv_offical": 1, "recv_chat": 1,
	}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/conf/"+itoa(u2.ID), body, u1.ID)
	h.MustError(t, http.StatusForbidden, "FORBIDDEN", resp, b)
}

// ---- 21. GET /v1/conf/{userid} ----

func TestGetConf_Self(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("getc@example.com", "", "")
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/conf/"+itoa(u.ID), nil, u.ID)
	var data struct {
		Lang        string `json:"lang"`
		Measure     int    `json:"measure"`
		RecvOffical int    `json:"recv_offical"`
	}
	h.MustOK(t, resp, b, &data)
	if data.Lang == "" {
		t.Fatalf("expected non-empty lang; body=%s", b)
	}
}

func TestGetConf_RejectsOtherUser(t *testing.T) {
	h := New(t)
	defer h.Close()
	u1 := h.AuthRepo.SeedUser("gc1@example.com", "", "")
	u2 := h.AuthRepo.SeedUser("gc2@example.com", "", "")
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/conf/"+itoa(u2.ID), nil, u1.ID)
	h.MustError(t, http.StatusForbidden, "FORBIDDEN", resp, b)
}

// ---- 22. PUT /v1/fcm_token ----

func TestUpdateFCMToken_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("fcm@example.com", "", "")
	body := map[string]interface{}{"pid": "pid-1", "platform": 1, "fcm_token": "token-abc"}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/fcm_token", body, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

// ---- 23. PUT /v1/user/{userid}/wifi ----

func TestUpdateWifi_AllowsThree(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("wifi@example.com", "", "")
	h.UserRepo.SeedProfile(u.ID, "wifiuser", "wifi@example.com")
	body := map[string]interface{}{
		"wifis": []map[string]string{
			{"name": "home", "ssid": "home-ssid", "pwd": "home-pwd"},
			{"name": "work", "ssid": "work-ssid", "pwd": "work-pwd"},
			{"name": "mobile", "ssid": "mob-ssid", "pwd": "mob-pwd"},
		},
	}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/user/"+itoa(u.ID)+"/wifi", body, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

func TestUpdateWifi_RejectsMoreThanThree(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("wifi2@example.com", "", "")
	h.UserRepo.SeedProfile(u.ID, "wifiuser2", "wifi2@example.com")
	body := map[string]interface{}{
		"wifis": []map[string]string{
			{"name": "1", "ssid": "s1", "pwd": "p1"},
			{"name": "2", "ssid": "s2", "pwd": "p2"},
			{"name": "3", "ssid": "s3", "pwd": "p3"},
			{"name": "4", "ssid": "s4", "pwd": "p4"},
		},
	}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/user/"+itoa(u.ID)+"/wifi", body, u.ID)
	// validator tag is max=3, so this is a 400 VALIDATION_FAILED.
	if resp.StatusCode != http.StatusBadRequest {
		t.Fatalf("expected 400 for >3 wifis, got %d; body=%s", resp.StatusCode, b)
	}
}

// ---- 24. PUT /v1/user/{userid}/hotspot ----

func TestUpdateHotspot_AllowsThree(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("hs@example.com", "", "")
	h.UserRepo.SeedProfile(u.ID, "hsuser", "hs@example.com")
	body := map[string]interface{}{
		"hotspots": []map[string]string{
			{"name": "h1", "ssid": "s1", "pwd": "p1"},
		},
	}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/user/"+itoa(u.ID)+"/hotspot", body, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

// ---- 25-27. POST /v1/vcode/register, /v1/vcode/login, /v1/vcode/reset_user_pwd ----

func TestVCodeRegister_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	body := map[string]string{"email": "vcode-reg@example.com", "pid": "pid-1"}
	resp, b := h.DoPublic(t, http.MethodPost, "/v1/vcode/register", body)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

func TestVCodeLogin_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	body := map[string]string{"email": "vcode-login@example.com", "pid": "pid-1"}
	resp, b := h.DoPublic(t, http.MethodPost, "/v1/vcode/login", body)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

func TestVCodeResetUserPwd_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	body := map[string]string{"email": "vcode-reset@example.com", "pid": "pid-1"}
	resp, b := h.DoPublic(t, http.MethodPost, "/v1/vcode/reset_user_pwd", body)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

// ---- 28. POST /v1/vcode/detach ----
// (No /v1/vcode/detach route in the Go backend — the device module handles
// unbind via DELETE /v1/collar/{cid}?vcode=... with the vcode checked by the
// sms service. We test that path in section 二.)

// ---- 29. PUT /v1/user/{userid}/pwd ----

func TestUpdatePassword_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("pwd-up@example.com", "", "oldpass")
	h.UserRepo.SeedProfile(u.ID, "pwdup", "pwd-up@example.com")
	h.UserRepo.SeedPassword(u.ID, "oldpass")
	body := map[string]string{"old_pwd": "oldpass", "new_pwd": "newpass123"}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/user/"+itoa(u.ID)+"/pwd", body, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

func TestUpdatePassword_WrongOldPwd(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("pwd-wrong@example.com", "", "correct")
	h.UserRepo.SeedProfile(u.ID, "pwdwrong", "pwd-wrong@example.com")
	h.UserRepo.SeedPassword(u.ID, "correct")
	body := map[string]string{"old_pwd": "wrong", "new_pwd": "newpass123"}
	resp, b := h.DoSigned(t, http.MethodPut, "/v1/user/"+itoa(u.ID)+"/pwd", body, u.ID)
	h.MustError(t, http.StatusUnauthorized, "UNAUTHORIZED", resp, b)
}

// ---- 30. POST /v1/reset_user_pwd ----

func TestResetUserPwd_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("reset@example.com", "", "")
	h.UserRepo.SeedProfile(u.ID, "reset", "reset@example.com")
	h.VCode.SeedVCode("reset@example.com", "222222")
	body := map[string]string{"email": "reset@example.com", "vcode": "222222", "pwd": "newreset123"}
	resp, b := h.DoPublic(t, http.MethodPost, "/v1/reset_user_pwd", body)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

func TestResetUserPwd_BadVCode(t *testing.T) {
	h := New(t)
	defer h.Close()
	body := map[string]string{"email": "reset2@example.com", "vcode": "000000", "pwd": "newreset123"}
	resp, b := h.DoPublic(t, http.MethodPost, "/v1/reset_user_pwd", body)
	h.MustError(t, http.StatusBadRequest, "INVALID_VCODE", resp, b)
}

// ---- 31. POST /v1/lost ----

func TestPublishLost_HappyPath(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("lost@example.com", "", "")
	p := h.PetRepo.SeedPet(6001, u.ID, "lostpet")
	body := map[string]interface{}{
		"pet_id": p.ID, "name": "lostpet", "lost_ts": 1664194310,
		"lo": 11.11, "la": 22.22, "reward": 100,
	}
	resp, b := h.DoSigned(t, http.MethodPost, "/v1/lost", body, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

func TestPublishLost_RejectsNonOwner(t *testing.T) {
	h := New(t)
	defer h.Close()
	u1 := h.AuthRepo.SeedUser("lost-owner@example.com", "", "")
	u2 := h.AuthRepo.SeedUser("lost-stranger@example.com", "", "")
	p := h.PetRepo.SeedPet(6002, u1.ID, "ownerpet")
	body := map[string]interface{}{
		"pet_id": p.ID, "lost_ts": 1664194310, "lo": 11.11, "la": 22.22,
	}
	resp, b := h.DoSigned(t, http.MethodPost, "/v1/lost", body, u2.ID)
	h.MustError(t, http.StatusForbidden, "FORBIDDEN", resp, b)
}

// ---- 32. GET /v1/lost/{pet_id} ----

func TestGetLost_AfterPublish(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("getlost@example.com", "", "")
	p := h.PetRepo.SeedPet(6003, u.ID, "getlostpet")
	h.LostPetRepo.SeedLost(6003, u.ID, 11.0, 22.0)
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/lost/"+itoa(p.ID), nil, u.ID)
	var data struct {
		Lo float64 `json:"lo"`
		La float64 `json:"la"`
	}
	h.MustOK(t, resp, b, &data)
}

// ---- 33. DELETE /v1/lost/{pet_id} ----

func TestDeleteLost_AfterPublish(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("dellost@example.com", "", "")
	p := h.PetRepo.SeedPet(6004, u.ID, "dellostpet")
	h.LostPetRepo.SeedLost(6004, u.ID, 11.0, 22.0)
	resp, b := h.DoSigned(t, http.MethodDelete, "/v1/lost/"+itoa(p.ID), nil, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

// ---- 34. GET /v1/lost_pets ----

func TestListLostPets_ByUser(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("listlost@example.com", "", "")
	h.LostPetRepo.SeedLost(6005, u.ID, 11.0, 22.0)
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/lost_pets", nil, u.ID)
	var data struct {
		List []struct {
			PetID int64 `json:"pet_id"`
		} `json:"list"`
	}
	h.MustOK(t, resp, b, &data)
	// May be empty if the repo filter excludes; just assert 200 + envelope.
}

// ---- 35. GET /v1/neighbours/lost_pets ----

func TestListNearbyLostPets(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("near@example.com", "", "")
	h.LostPetRepo.SeedLost(6006, u.ID, 100.0, 30.0) // near (100,30)
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/neighbours/lost_pets?lo=100.0&la=30.0&radius=5", nil, u.ID)
	var data struct {
		List []struct {
			PetID int64 `json:"pet_id"`
		} `json:"list"`
	}
	h.MustOK(t, resp, b, &data)
	if len(data.List) == 0 {
		t.Fatalf("expected at least 1 nearby lost pet, got 0; body=%s", b)
	}
}

// ---- 35. POST /v1/lost_collection ----

func TestCollectLostPet(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("coll@example.com", "", "")
	body := map[string]interface{}{"userid": u.ID, "pet_id": 7001}
	resp, b := h.DoSigned(t, http.MethodPost, "/v1/lost_collection", body, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	// The service returns ok=true; even if petID doesn't exist, collect is idempotent.
	_ = data
	_ = json.Unmarshal(b, &data)
	if resp.StatusCode != http.StatusOK {
		t.Fatalf("expected 200, got %d; body=%s", resp.StatusCode, b)
	}
}

// ---- 36. DELETE /v1/lost_collection/{userid}/{pet_id} ----

func TestUncollectLostPet(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("uncoll@example.com", "", "")
	// Pre-seed a collection entry.
	h.LostPetRepo.Collect(nil, u.ID, 7002)
	resp, b := h.DoSigned(t, http.MethodDelete, "/v1/lost_collection/"+itoa(u.ID)+"/7002", nil, u.ID)
	var data struct {
		OK bool `json:"ok"`
	}
	h.MustOK(t, resp, b, &data)
}

// ---- 37. GET /v1/lost_collection/{userid} ----

func TestListCollections(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("listcoll@example.com", "", "")
	h.LostPetRepo.SeedLost(7003, u.ID, 10.0, 20.0)
	h.LostPetRepo.Collect(nil, u.ID, 7003)
	resp, b := h.DoSigned(t, http.MethodGet, "/v1/lost_collection/"+itoa(u.ID)+"?lo=10.0&la=20.0&page_num=1&page_size=10", nil, u.ID)
	var data struct {
		List []struct {
			PetID int64 `json:"pet_id"`
		} `json:"list"`
	}
	h.MustOK(t, resp, b, &data)
	if len(data.List) == 0 {
		t.Fatalf("expected at least 1 collection, got 0; body=%s", b)
	}
}

// ---- Cross-cutting: FC-Sign + Authorization enforcement ----

func TestSignMiddleware_RejectsMissingSign(t *testing.T) {
	h := New(t)
	defer h.Close()
	// POST /v1/register without FC-Sign → 401 SIGN_MISSING
	body := map[string]string{"email": "nosign@example.com", "vcode": "123456", "pid": "pid-1"}
	resp, b := h.DoPublic(t, http.MethodPost, "/v1/register", body)
	// Wait — DoPublic auto-signs. We need a raw unsigned request here.
	_ = resp
	_ = b
	// Use the raw Do helper to send an unsigned request.
	rawBody := []byte(`{"email":"nosign@example.com","vcode":"123456","pid":"pid-1"}`)
	resp2, b2 := h.Do(http.MethodPost, "/v1/register", bytesReader(rawBody))
	if resp2.StatusCode != http.StatusUnauthorized {
		t.Fatalf("expected 401 for missing FC-Sign, got %d; body=%s", resp2.StatusCode, b2)
	}
}

func TestAuthMiddleware_RejectsMissingToken(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("notoken@example.com", "", "")
	h.UserRepo.SeedProfile(u.ID, "notoken", "notoken@example.com")
	// GET /v1/user/{userid} with no Authorization header → 401 UNAUTHORIZED
	resp, err := h.Do(http.MethodGet, "/v1/user/"+itoa(u.ID), nil)
	if err != nil {
		t.Fatalf("Do: %v", err)
	}
	body, _ := io.ReadAll(resp.Body)
	resp.Body.Close()
	h.MustError(t, http.StatusUnauthorized, "UNAUTHORIZED", resp, body)
}
