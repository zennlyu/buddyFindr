package api

import (
	"context"
	"encoding/json"
	"io"
	"net/http"
	"strings"
	"testing"
	"time"
)

// denyLimiter always rejects, simulating an exhausted per-IP bucket.
type denyLimiter struct{}

func (denyLimiter) Allow(context.Context, string, int, time.Duration) (bool, error) {
	return false, nil
}

func TestPublicWriteRateLimited(t *testing.T) {
	h := newHarness(t, 60, denyLimiter{})
	defer h.Close()

	// The limiter runs before FC-Sign, so an unsigned body still gets 429.
	resp, err := h.Do(http.MethodPost, "/v1/login", strings.NewReader(`{}`))
	if err != nil {
		t.Fatal(err)
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusTooManyRequests {
		t.Fatalf("status = %d, want 429", resp.StatusCode)
	}
	body, _ := io.ReadAll(resp.Body)
	var env struct {
		Reason string `json:"reason"`
	}
	if err := json.Unmarshal(body, &env); err != nil {
		t.Fatalf("decode: %v (%s)", err, body)
	}
	if env.Reason != "RATE_LIMITED" {
		t.Fatalf("reason = %q, want RATE_LIMITED", env.Reason)
	}
}

func TestAuthRateLimitDisabledAllowsRequest(t *testing.T) {
	h := newHarness(t, 0, denyLimiter{})
	defer h.Close()

	resp, err := h.Do(http.MethodPost, "/v1/login", strings.NewReader(`{}`))
	if err != nil {
		t.Fatal(err)
	}
	defer resp.Body.Close()
	if resp.StatusCode == http.StatusTooManyRequests {
		t.Fatal("AUTH_RATE_LIMIT_PER_MINUTE=0 must disable limiting")
	}
}
