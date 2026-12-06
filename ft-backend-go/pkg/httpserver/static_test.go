package httpserver

import (
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"testing"
)

func TestStaticFiles(t *testing.T) {
	dir := t.TempDir()
	if err := os.WriteFile(filepath.Join(dir, "a.txt"), []byte("hello"), 0o600); err != nil {
		t.Fatal(err)
	}
	if err := os.Mkdir(filepath.Join(dir, "sub"), 0o700); err != nil {
		t.Fatal(err)
	}
	h := StaticFiles(dir)

	t.Run("serves a file", func(t *testing.T) {
		rec := httptest.NewRecorder()
		h.ServeHTTP(rec, httptest.NewRequest(http.MethodGet, "/a.txt", nil))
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
			h.ServeHTTP(rec, httptest.NewRequest(http.MethodGet, p, nil))
			if rec.Code == http.StatusOK && rec.Body.String() == "secret" {
				t.Fatalf("%s leaked a file outside the root", p)
			}
		}
	})
	t.Run("refuses directory listing", func(t *testing.T) {
		for _, p := range []string{"/", "/sub/"} {
			rec := httptest.NewRecorder()
			h.ServeHTTP(rec, httptest.NewRequest(http.MethodGet, p, nil))
			if rec.Code != http.StatusNotFound {
				t.Fatalf("%s: status = %d, want 404", p, rec.Code)
			}
		}
	})
}
