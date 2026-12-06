package httpserver

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestHealthLivenessIsDependencyFree(t *testing.T) {
	h := Health{Checks: map[string]CheckFunc{
		"postgres": func(context.Context) error { return errors.New("down") },
	}}
	rec := httptest.NewRecorder()
	h.Liveness(rec, httptest.NewRequest("GET", "/healthz", nil))
	if rec.Code != http.StatusOK {
		t.Fatalf("liveness status = %d, want 200", rec.Code)
	}
}

func TestHealthReadiness(t *testing.T) {
	tests := []struct {
		name       string
		checks     map[string]CheckFunc
		wantStatus int
		wantReason string
	}{
		{"no checks", nil, http.StatusOK, "OK"},
		{"all healthy", map[string]CheckFunc{
			"postgres": func(context.Context) error { return nil },
			"redis":    func(context.Context) error { return nil },
		}, http.StatusOK, "OK"},
		{"one failing", map[string]CheckFunc{
			"postgres": func(context.Context) error { return errors.New("down") },
		}, http.StatusServiceUnavailable, "NOT_READY"},
	}
	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			rec := httptest.NewRecorder()
			Health{Checks: tc.checks}.Readiness(rec, httptest.NewRequest("GET", "/readyz", nil))
			if rec.Code != tc.wantStatus {
				t.Fatalf("status = %d, want %d", rec.Code, tc.wantStatus)
			}
			var body StandardResponse
			if err := json.Unmarshal(rec.Body.Bytes(), &body); err != nil {
				t.Fatalf("decode: %v", err)
			}
			if body.Reason != tc.wantReason {
				t.Fatalf("reason = %q, want %q", body.Reason, tc.wantReason)
			}
		})
	}
}
