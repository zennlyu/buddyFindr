package httpserver

import (
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestCORSMiddleware(t *testing.T) {
	next := func(w http.ResponseWriter, _ *http.Request) { w.WriteHeader(http.StatusOK) }

	tests := []struct {
		name          string
		allowed       []string
		origin        string
		method        string
		wantStatus    int
		wantAllowOrig string
	}{
		{"allowed origin", []string{"https://app.example"}, "https://app.example", http.MethodGet, 200, "https://app.example"},
		{"disallowed origin", []string{"https://app.example"}, "https://evil.example", http.MethodGet, 200, ""},
		{"empty allowlist", nil, "https://app.example", http.MethodGet, 200, ""},
		{"preflight", []string{"https://app.example"}, "https://app.example", http.MethodOptions, 204, "https://app.example"},
	}
	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			req := httptest.NewRequest(tc.method, "/v1/whatever", nil)
			if tc.origin != "" {
				req.Header.Set("Origin", tc.origin)
			}
			rec := httptest.NewRecorder()
			CORSMiddleware(tc.allowed)(http.HandlerFunc(next)).ServeHTTP(rec, req)
			if rec.Code != tc.wantStatus {
				t.Fatalf("status = %d, want %d", rec.Code, tc.wantStatus)
			}
			if got := rec.Header().Get("Access-Control-Allow-Origin"); got != tc.wantAllowOrig {
				t.Fatalf("Access-Control-Allow-Origin = %q, want %q", got, tc.wantAllowOrig)
			}
		})
	}
}
