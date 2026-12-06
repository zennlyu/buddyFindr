package api

import (
	"bytes"
	"encoding/json"
	"mime/multipart"
	"net/http"
	"testing"
)

// TestUploadAvatar_BearerOnly pins ADR-0006: multipart uploads are
// authenticated by the Bearer token and do NOT require FC-Sign (which cannot
// be computed over a client encoder's multipart bytes).
func TestUploadAvatar_BearerOnly(t *testing.T) {
	h := New(t)
	defer h.Close()
	u := h.AuthRepo.SeedUser("upload-bearer@example.com", "", "")
	access, _ := h.TokenFor(u.ID)

	var buf bytes.Buffer
	mw := multipart.NewWriter(&buf)
	fw, err := mw.CreateFormFile("file", "test.png")
	if err != nil {
		t.Fatalf("create form file: %v", err)
	}
	_, _ = fw.Write([]byte("fake-image-bytes"))
	_ = mw.Close()

	req, err := http.NewRequest(http.MethodPost, h.BaseURL()+"/v1/upload/avt/bearer-uuid", &buf)
	if err != nil {
		t.Fatalf("new request: %v", err)
	}
	req.Header.Set("Content-Type", mw.FormDataContentType())
	req.Header.Set("Authorization", "Bearer "+access)
	// Deliberately no FC-Sign header.
	resp, err := http.DefaultClient.Do(req)
	if err != nil {
		t.Fatalf("do request: %v", err)
	}
	defer resp.Body.Close()

	var env struct {
		Code int `json:"code"`
		Data struct {
			Path string `json:"path"`
		} `json:"data"`
	}
	if err := json.NewDecoder(resp.Body).Decode(&env); err != nil {
		t.Fatalf("decode: %v", err)
	}
	if resp.StatusCode != http.StatusOK || env.Code != 0 {
		t.Fatalf("status=%d code=%d; want 200/0", resp.StatusCode, env.Code)
	}
	if env.Data.Path == "" {
		t.Fatal("expected a non-empty upload path")
	}
}
