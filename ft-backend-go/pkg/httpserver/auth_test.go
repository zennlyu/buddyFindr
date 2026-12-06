package httpserver

import (
	"context"
	"errors"
	"net/http"
	"net/http/httptest"
	"testing"
)

type fakeVerifier struct {
	userID string
	err    error
}

func (f fakeVerifier) VerifyAccessToken(context.Context, string) (string, error) {
	return f.userID, f.err
}

func TestAuthMiddlewareRejectsMissingOrMalformedHeader(t *testing.T) {
	mw := AuthMiddleware(fakeVerifier{userID: "42"}, discardLogger())
	for _, header := range []string{"", "Token abc", "Bearer", "Basic abc"} {
		req := httptest.NewRequest(http.MethodGet, "/v1/pets/1", nil)
		if header != "" {
			req.Header.Set("Authorization", header)
		}
		rec := httptest.NewRecorder()
		mw(http.HandlerFunc(func(http.ResponseWriter, *http.Request) {
			t.Fatal("next must not run")
		})).ServeHTTP(rec, req)
		if rec.Code != http.StatusUnauthorized {
			t.Fatalf("header %q: status = %d, want 401", header, rec.Code)
		}
	}
}

func TestAuthMiddlewareRejectsVerifierError(t *testing.T) {
	mw := AuthMiddleware(fakeVerifier{err: errors.New("expired")}, discardLogger())
	req := httptest.NewRequest(http.MethodGet, "/v1/pets/1", nil)
	req.Header.Set("Authorization", "Bearer bad")
	rec := httptest.NewRecorder()
	mw(http.HandlerFunc(func(http.ResponseWriter, *http.Request) {
		t.Fatal("next must not run")
	})).ServeHTTP(rec, req)
	if rec.Code != http.StatusUnauthorized {
		t.Fatalf("status = %d, want 401", rec.Code)
	}
}

func TestAuthMiddlewareInjectsUserID(t *testing.T) {
	mw := AuthMiddleware(fakeVerifier{userID: "42"}, discardLogger())
	var got string
	req := httptest.NewRequest(http.MethodGet, "/v1/pets/1", nil)
	req.Header.Set("Authorization", "Bearer good")
	rec := httptest.NewRecorder()
	mw(http.HandlerFunc(func(_ http.ResponseWriter, r *http.Request) {
		got = UserIDFromContext(r.Context())
	})).ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Fatalf("status = %d, want 200", rec.Code)
	}
	if got != "42" {
		t.Fatalf("userID = %q, want 42", got)
	}
}
