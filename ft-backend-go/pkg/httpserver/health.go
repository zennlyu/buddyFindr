package httpserver

import (
	"context"
	"net/http"
	"time"
)

// CheckFunc probes one dependency. A nil error means healthy.
type CheckFunc func(ctx context.Context) error

// Health serves liveness and readiness probes.
type Health struct {
	// Checks are dependency probes run by Readiness (e.g. postgres, redis).
	Checks map[string]CheckFunc
	// Timeout bounds each check; zero uses 2s.
	Timeout time.Duration
}

// Liveness reports that the process is up. It never touches dependencies.
func (h Health) Liveness(w http.ResponseWriter, _ *http.Request) {
	RespondOK(w, map[string]string{"status": "ok"})
}

// Readiness reports 503 when any dependency check fails, listing the failures.
func (h Health) Readiness(w http.ResponseWriter, r *http.Request) {
	timeout := h.Timeout
	if timeout == 0 {
		timeout = 2 * time.Second
	}
	failed := make([]string, 0)
	for name, check := range h.Checks {
		ctx, cancel := context.WithTimeout(r.Context(), timeout)
		err := check(ctx)
		cancel()
		if err != nil {
			failed = append(failed, name)
		}
	}
	if len(failed) > 0 {
		writeJSON(w, http.StatusServiceUnavailable, StandardResponse{
			Code:    http.StatusServiceUnavailable,
			Reason:  "NOT_READY",
			Message: "dependency check failed",
			Data:    map[string]interface{}{"failed": failed},
		})
		return
	}
	RespondOK(w, map[string]string{"status": "ready"})
}
