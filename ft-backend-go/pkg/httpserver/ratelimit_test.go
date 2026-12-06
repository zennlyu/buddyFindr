package httpserver

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"
)

type fakeLimiter struct {
	allow bool
	err   error
	keys  []string
}

func (f *fakeLimiter) Allow(_ context.Context, key string, _ int, _ time.Duration) (bool, error) {
	f.keys = append(f.keys, key)
	return f.allow, f.err
}

func TestRateLimitMiddlewareRejects(t *testing.T) {
	limiter := &fakeLimiter{allow: false}
	mw := RateLimitMiddleware(limiter, func(r *http.Request) string { return "k" },
		10, time.Minute, discardLogger())
	rec := httptest.NewRecorder()
	mw(http.HandlerFunc(func(http.ResponseWriter, *http.Request) {
		t.Fatal("next handler must not run when limited")
	})).ServeHTTP(rec, httptest.NewRequest(http.MethodPost, "/v1/login", nil))

	if rec.Code != http.StatusTooManyRequests {
		t.Fatalf("status = %d, want 429", rec.Code)
	}
	var env StandardResponse
	if err := json.Unmarshal(rec.Body.Bytes(), &env); err != nil {
		t.Fatalf("decode: %v", err)
	}
	if env.Reason != "RATE_LIMITED" {
		t.Fatalf("reason = %q", env.Reason)
	}
}

func TestRateLimitMiddlewareFailsOpen(t *testing.T) {
	limiter := &fakeLimiter{err: errors.New("redis down")}
	mw := RateLimitMiddleware(limiter, func(r *http.Request) string { return "k" },
		10, time.Minute, discardLogger())
	called := false
	rec := httptest.NewRecorder()
	mw(http.HandlerFunc(func(http.ResponseWriter, *http.Request) { called = true })).
		ServeHTTP(rec, httptest.NewRequest(http.MethodPost, "/v1/login", nil))
	if !called {
		t.Fatal("limiter errors must fail open")
	}
}

func TestClientIP(t *testing.T) {
	req := httptest.NewRequest(http.MethodGet, "/", nil)
	req.RemoteAddr = "203.0.113.9:4321"
	if got := ClientIP(req, false); got != "203.0.113.9" {
		t.Fatalf("remote ip = %q", got)
	}
	req.Header.Set("X-Forwarded-For", "198.51.100.1, 10.0.0.1")
	if got := ClientIP(req, false); got != "203.0.113.9" {
		t.Fatalf("proxy header must be ignored without trustProxy: %q", got)
	}
	if got := ClientIP(req, true); got != "198.51.100.1" {
		t.Fatalf("trusted proxy ip = %q", got)
	}
}
