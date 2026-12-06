package httpserver

import (
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strconv"
	"testing"
	"time"
)

func TestStaticFiles(t *testing.T) {
	dir := t.TempDir()
	if err := os.WriteFile(filepath.Join(dir, "a.txt"), []byte("hello"), 0o600); err != nil {
		t.Fatal(err)
	}
	if err := os.Mkdir(filepath.Join(dir, "sub"), 0o700); err != nil {
		t.Fatal(err)
	}
	secret := "test-static-secret"
	h := StaticFiles(dir, secret, false)

	signed := func(p string) string {
		exp := time.Now().Add(time.Hour).Unix()
		return p + "?exp=" + strconv.FormatInt(exp, 10) + "&sig=" + SignPath(secret, p, exp)
	}

	t.Run("serves a signed file", func(t *testing.T) {
		rec := httptest.NewRecorder()
		h.ServeHTTP(rec, httptest.NewRequest(http.MethodGet, signed("/uploads/a.txt"), nil))
		if rec.Code != http.StatusOK || rec.Body.String() != "hello" {
			t.Fatalf("status=%d body=%q", rec.Code, rec.Body.String())
		}
		if got := rec.Header().Get("X-Content-Type-Options"); got != "nosniff" {
			t.Fatalf("nosniff header = %q", got)
		}
	})
	t.Run("refuses path traversal", func(t *testing.T) {
		parent := filepath.Dir(dir)
		if err := os.WriteFile(filepath.Join(parent, "secret.txt"), []byte("secret"), 0o600); err != nil {
			t.Fatal(err)
		}
		for _, p := range []string{"/../secret.txt", "/%2e%2e/secret.txt"} {
			rec := httptest.NewRecorder()
			h.ServeHTTP(rec, httptest.NewRequest(http.MethodGet, signed(p), nil))
			if rec.Code == http.StatusOK && rec.Body.String() == "secret" {
				t.Fatalf("%s leaked a file outside the root", p)
			}
		}
	})
	t.Run("rejects unsigned and expired URLs", func(t *testing.T) {
		for _, p := range []string{"/uploads/a.txt", "/uploads/a.txt?exp=1&sig=deadbeef"} {
			rec := httptest.NewRecorder()
			h.ServeHTTP(rec, httptest.NewRequest(http.MethodGet, p, nil))
			if rec.Code != http.StatusForbidden {
				t.Fatalf("%s: status = %d, want 403", p, rec.Code)
			}
		}
	})
	t.Run("legacy unsigned files only when explicitly enabled", func(t *testing.T) {
		legacy := StaticFiles(dir, secret, true)
		rec := httptest.NewRecorder()
		legacy.ServeHTTP(rec, httptest.NewRequest(http.MethodGet, "/uploads/a.txt", nil))
		if rec.Code != http.StatusOK {
			t.Fatalf("legacy status = %d, want 200", rec.Code)
		}
	})
	t.Run("refuses directory listing", func(t *testing.T) {
		for _, p := range []string{"/uploads/", "/uploads/sub/"} {
			rec := httptest.NewRecorder()
			h.ServeHTTP(rec, httptest.NewRequest(http.MethodGet, signed(p), nil))
			if rec.Code != http.StatusNotFound {
				t.Fatalf("%s: status = %d, want 404", p, rec.Code)
			}
		}
	})
}
