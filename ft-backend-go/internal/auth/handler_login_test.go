package auth

import (
	"context"
	"encoding/json"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

type fakeAuthService struct {
	loginErr    error
	loginCalls  int
	loginResult *TokenPair
}

func (f *fakeAuthService) VerifyAccessToken(context.Context, string) (string, error) {
	return "", nil
}
func (f *fakeAuthService) CheckEmail(context.Context, string) (bool, error) { return true, nil }
func (f *fakeAuthService) CheckPhone(context.Context, string) (bool, error) { return true, nil }
func (f *fakeAuthService) CheckUser(context.Context, string) (bool, error)  { return true, nil }
func (f *fakeAuthService) RegisterWithEmail(context.Context, string, string) (*TokenPair, error) {
	return &TokenPair{}, nil
}
func (f *fakeAuthService) LoginWithVCode(context.Context, string, string) (*TokenPair, error) {
	return &TokenPair{}, nil
}
func (f *fakeAuthService) LoginWithPassword(context.Context, string, string) (*TokenPair, error) {
	f.loginCalls++
	return f.loginResult, f.loginErr
}
func (f *fakeAuthService) LoginWithPhone(context.Context, string, string, string) (*TokenPair, error) {
	return &TokenPair{}, nil
}
func (f *fakeAuthService) LoginWithThirdParty(context.Context, ThirdPartyChannel, string, string, string) (*TokenPair, error) {
	return &TokenPair{}, nil
}
func (f *fakeAuthService) ResetPassword(context.Context, string, string, string) error { return nil }
func (f *fakeAuthService) Refresh(context.Context, string, string) (*TokenPair, error) {
	return &TokenPair{}, nil
}

type fakeAttemptLimiter struct {
	allowed bool
	resets  int
}

func (f *fakeAttemptLimiter) Allow(context.Context, string, int, time.Duration) (bool, error) {
	return f.allowed, nil
}
func (f *fakeAttemptLimiter) Reset(context.Context, string) error {
	f.resets++
	return nil
}

func newTestHandler(svc Service, limiter AttemptLimiter) *Handler {
	return NewHandler(svc, slog.New(slog.NewTextHandler(io.Discard, nil)), limiter, DefaultLoginPolicy)
}

func loginRequest(t *testing.T) *http.Request {
	t.Helper()
	body := strings.NewReader(`{"user":"a@example.com","pwd":"secret1","pid":"pid-1"}`)
	req := httptest.NewRequest(http.MethodPost, "/v1/login", body)
	req.Header.Set("Content-Type", "application/json")
	return req
}

func TestLoginPassword_LockedOut(t *testing.T) {
	svc := &fakeAuthService{}
	limiter := &fakeAttemptLimiter{allowed: false}
	rec := httptest.NewRecorder()
	newTestHandler(svc, limiter).loginPassword(rec, loginRequest(t))

	if rec.Code != http.StatusTooManyRequests {
		t.Fatalf("status = %d, want 429", rec.Code)
	}
	if svc.loginCalls != 0 {
		t.Fatal("service must not be called while locked out")
	}
	var env httpserver.StandardResponse
	if err := json.Unmarshal(rec.Body.Bytes(), &env); err != nil {
		t.Fatalf("decode: %v", err)
	}
	if env.Reason != "ACCOUNT_LOCKED" {
		t.Fatalf("reason = %q", env.Reason)
	}
}

func TestLoginPassword_ResetsCounterOnSuccess(t *testing.T) {
	svc := &fakeAuthService{loginResult: &TokenPair{AccessToken: "a", RefreshToken: "r"}}
	limiter := &fakeAttemptLimiter{allowed: true}
	rec := httptest.NewRecorder()
	newTestHandler(svc, limiter).loginPassword(rec, loginRequest(t))

	if rec.Code != http.StatusOK {
		t.Fatalf("status = %d, want 200", rec.Code)
	}
	if limiter.resets != 1 {
		t.Fatalf("resets = %d, want 1 after success", limiter.resets)
	}
}

func TestLoginPassword_FailureKeepsCounter(t *testing.T) {
	svc := &fakeAuthService{loginErr: ErrInvalidCredentials}
	limiter := &fakeAttemptLimiter{allowed: true}
	rec := httptest.NewRecorder()
	newTestHandler(svc, limiter).loginPassword(rec, loginRequest(t))

	if rec.Code != http.StatusUnauthorized {
		t.Fatalf("status = %d, want 401", rec.Code)
	}
	if limiter.resets != 0 {
		t.Fatalf("resets = %d, want 0 after a failed login", limiter.resets)
	}
}
