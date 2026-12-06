package httpserver

import (
	"crypto/hmac"
	"crypto/md5"
	"encoding/hex"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

const testSignSecret = "unit-test-sign-secret"

func signBody(body []byte) string {
	mac := hmac.New(md5.New, []byte(testSignSecret))
	mac.Write(body)
	return hex.EncodeToString(mac.Sum(nil))
}

func TestSignMiddlewareAcceptsValidSignature(t *testing.T) {
	body := []byte(`{"a":1}`)
	mw := SignMiddleware(testSignSecret, discardLogger())
	req := httptest.NewRequest(http.MethodPost, "/v1/pets", strings.NewReader(string(body)))
	req.Header.Set("FC-Sign", signBody(body))
	var got []byte
	rec := httptest.NewRecorder()
	mw(http.HandlerFunc(func(_ http.ResponseWriter, r *http.Request) {
		got, _ = io.ReadAll(r.Body)
	})).ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Fatalf("status = %d, want 200", rec.Code)
	}
	if string(got) != string(body) {
		t.Fatalf("body not restored: %q", got)
	}
}

func TestSignMiddlewareRejectsMissingSignature(t *testing.T) {
	mw := SignMiddleware(testSignSecret, discardLogger())
	rec := httptest.NewRecorder()
	mw(http.HandlerFunc(func(http.ResponseWriter, *http.Request) {
		t.Fatal("next must not run")
	})).ServeHTTP(rec, httptest.NewRequest(http.MethodPost, "/v1/pets", strings.NewReader(`{}`)))
	if rec.Code != http.StatusUnauthorized {
		t.Fatalf("status = %d, want 401", rec.Code)
	}
	if !strings.Contains(rec.Body.String(), "SIGN_MISSING") {
		t.Fatalf("body = %s", rec.Body.String())
	}
}

func TestSignMiddlewareRejectsWrongSignature(t *testing.T) {
	mw := SignMiddleware(testSignSecret, discardLogger())
	req := httptest.NewRequest(http.MethodPost, "/v1/pets", strings.NewReader(`{}`))
	req.Header.Set("FC-Sign", "deadbeef")
	rec := httptest.NewRecorder()
	mw(http.HandlerFunc(func(http.ResponseWriter, *http.Request) {
		t.Fatal("next must not run")
	})).ServeHTTP(rec, req)
	if rec.Code != http.StatusUnauthorized {
		t.Fatalf("status = %d, want 401", rec.Code)
	}
	if !strings.Contains(rec.Body.String(), "SIGN_INVALID") {
		t.Fatalf("body = %s", rec.Body.String())
	}
}

func TestSignMiddlewareRejectsTamperedBody(t *testing.T) {
	original := []byte(`{"a":1}`)
	mw := SignMiddleware(testSignSecret, discardLogger())
	req := httptest.NewRequest(http.MethodPost, "/v1/pets", strings.NewReader(`{"a":2}`))
	req.Header.Set("FC-Sign", signBody(original))
	rec := httptest.NewRecorder()
	mw(http.HandlerFunc(func(http.ResponseWriter, *http.Request) {
		t.Fatal("next must not run")
	})).ServeHTTP(rec, req)
	if rec.Code != http.StatusUnauthorized {
		t.Fatalf("status = %d, want 401", rec.Code)
	}
}

func TestSignMiddlewareBypassesReads(t *testing.T) {
	mw := SignMiddleware(testSignSecret, discardLogger())
	rec := httptest.NewRecorder()
	mw(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusNoContent)
	})).ServeHTTP(rec, httptest.NewRequest(http.MethodGet, "/v1/pets/1", nil))
	if rec.Code != http.StatusNoContent {
		t.Fatalf("status = %d, want 204", rec.Code)
	}
}

func TestSignMiddlewareMissingSecret(t *testing.T) {
	mw := SignMiddleware("", discardLogger())
	rec := httptest.NewRecorder()
	mw(http.HandlerFunc(func(http.ResponseWriter, *http.Request) {
		t.Fatal("next must not run")
	})).ServeHTTP(rec, httptest.NewRequest(http.MethodPost, "/v1/pets", strings.NewReader(`{}`)))
	if rec.Code != http.StatusInternalServerError {
		t.Fatalf("status = %d, want 500", rec.Code)
	}
}

func TestSignMiddlewareAcceptsPreviousSecretDuringRotation(t *testing.T) {
	body := []byte(`{"a":1}`)
	oldSig := signBodyWithSecret(body, "old-secret")

	mw := SignMiddlewareWithPrevious("new-secret", "old-secret", discardLogger())
	req := httptest.NewRequest(http.MethodPost, "/v1/pets", strings.NewReader(string(body)))
	req.Header.Set("FC-Sign", oldSig)
	rec := httptest.NewRecorder()
	mw(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusNoContent)
	})).ServeHTTP(rec, req)
	if rec.Code != http.StatusNoContent {
		t.Fatalf("previous secret rejected: status = %d", rec.Code)
	}

	closed := SignMiddleware("new-secret", discardLogger())
	req = httptest.NewRequest(http.MethodPost, "/v1/pets", strings.NewReader(string(body)))
	req.Header.Set("FC-Sign", oldSig)
	rec = httptest.NewRecorder()
	closed(http.HandlerFunc(func(http.ResponseWriter, *http.Request) {
		t.Fatal("next must not run after rotation window closes")
	})).ServeHTTP(rec, req)
	if rec.Code != http.StatusUnauthorized {
		t.Fatalf("closed window accepted old signature: status = %d", rec.Code)
	}
}

func signBodyWithSecret(body []byte, secret string) string {
	mac := hmac.New(md5.New, []byte(secret))
	mac.Write(body)
	return hex.EncodeToString(mac.Sum(nil))
}
