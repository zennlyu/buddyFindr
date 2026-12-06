// Package api provides an HTTP integration test harness for the Go backend.
//
// It builds a real chi router with the same middleware chain as cmd/api/main.go
// (SignMiddleware + AuthMiddleware), but wires every service with in-memory
// repository stubs so tests can exercise the full HTTP stack — signature
// verification, JWT auth, routing, validation, ownership checks, error
// mapping — without a database or Redis.
//
// The harness exposes helpers (Do, DoJSON, DoSigned) that auto-sign request
// bodies with HMAC-MD5 and attach a real Bearer JWT, so each test reads like
// a curl against the documented API.
package api

import (
	"bytes"
	"context"
	"crypto/hmac"
	"crypto/md5"
	"encoding/hex"
	"encoding/json"
	"io"
	"net/http"
	"net/http/httptest"
	"strconv"
	"strings"
	"testing"
	"time"

	"github.com/go-chi/chi/v5"
	"log/slog"

	"github.com/FurTrax/ft-backend-go/internal/app"
	"github.com/FurTrax/ft-backend-go/internal/auth"
	"github.com/FurTrax/ft-backend-go/internal/avatar"
	"github.com/FurTrax/ft-backend-go/internal/breed"
	"github.com/FurTrax/ft-backend-go/internal/chat"
	"github.com/FurTrax/ft-backend-go/internal/device"
	"github.com/FurTrax/ft-backend-go/internal/lostpet"
	"github.com/FurTrax/ft-backend-go/internal/notify"
	"github.com/FurTrax/ft-backend-go/internal/pet"
	"github.com/FurTrax/ft-backend-go/internal/secpass"
	"github.com/FurTrax/ft-backend-go/internal/sms"
	"github.com/FurTrax/ft-backend-go/internal/sn"
	"github.com/FurTrax/ft-backend-go/internal/social"
	"github.com/FurTrax/ft-backend-go/internal/upload"
	"github.com/FurTrax/ft-backend-go/internal/user"
	"github.com/FurTrax/ft-backend-go/internal/userconfig"
	"github.com/FurTrax/ft-backend-go/internal/zone"
	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
	"github.com/FurTrax/ft-backend-go/pkg/ws"
)

// SignSecret is the shared HMAC-MD5 secret used by SignMiddleware in tests.
// It mirrors the documented FC-Sign scheme: hex(hmac_md5(secret, body)).
const SignSecret = "test-only-sign-secret-not-a-production-key"

// JWTSecret is the HMAC secret used to issue/verify test JWTs.
const JWTSecret = "test-jwt-secret"

// Harness is the integration test fixture. It holds the in-memory repo
// stubs (so tests can pre-seed state), the real chi router, and an
// httptest.Server the test client talks to.
type Harness struct {
	t      *testing.T
	server *httptest.Server
	// Router is the real production route topology, exposed for contract tests.
	Router chi.Router
	logger *slog.Logger

	jwt *auth.JWTManager

	// In-memory repo stubs — tests read/write these directly to set up state.
	AuthRepo    *MemAuthRepo
	UserRepo    *MemUserRepo
	PetRepo     *MemPetRepo
	LostPetRepo *MemLostPetRepo
	DeviceRepo  *MemDeviceRepo
	SocialRepo  *MemSocialRepo
	ChatRepo    *MemChatRepo
	NotifyRepo  *MemNotifyRepo
	ConfigRepo  *MemConfigRepo
	UploadStore *MemUploadStore
	ZoneRepo    *MemZoneRepo
	BreedRepo   *MemBreedRepo
	AvatarRepo  *MemAvatarRepo

	// Stubs for external dependencies.
	VCode     *StubVCodeStore // implements auth/user/device VCodeChecker
	FCM       *StubFCMClient  // captures Send calls
	ChatHub   *ws.Hub         // real hub (in-process) for WS delivery
	NotifyHub *ws.Hub

	// Services (exposed for tests that want to call service-layer helpers
	// directly to set up state, e.g. seed a user).
	AuthSvc    auth.Service
	UserSvc    user.Service
	PetSvc     pet.Service
	LostPetSvc lostpet.Service
	DeviceSvc  device.Service
	SocialSvc  social.Service
	ChatSvc    chat.Service
	NotifySvc  notify.Service
	UploadSvc  upload.Service

	SmsSvc sms.Service
}

// New constructs a Harness wired with in-memory stubs and starts an
// httptest.Server. Call h.Close() when the test finishes.
func New(t *testing.T) *Harness {
	return newHarness(t, 1000, stubLimiter{})
}

// newHarness allows tests to inject a denying/limited RateLimiter.
func newHarness(t *testing.T, authRateLimit int, limiter httpserver.RateLimiter) *Harness {
	t.Helper()
	logger := slog.New(slog.NewTextHandler(io.Discard, nil))

	h := &Harness{
		t:           t,
		logger:      logger,
		AuthRepo:    newMemAuthRepo(),
		UserRepo:    newMemUserRepo(),
		PetRepo:     newMemPetRepo(),
		LostPetRepo: newMemLostPetRepo(),
		DeviceRepo:  newMemDeviceRepo(),
		SocialRepo:  newMemSocialRepo(),
		ChatRepo:    newMemChatRepo(),
		NotifyRepo:  newMemNotifyRepo(),
		ConfigRepo:  newMemConfigRepo(),
		UploadStore: newMemUploadStore(),
		ZoneRepo:    newMemZoneRepo(),
		BreedRepo:   newMemBreedRepo(),
		AvatarRepo:  newMemAvatarRepo(),
		VCode:       newStubVCodeStore(),
		FCM:         newStubFCMClient(),
	}

	// Real JWT manager with a fixed test secret — tokens are real and the
	// AuthMiddleware will verify them end-to-end.
	h.jwt = auth.NewJWTManager(auth.JWTConfig{
		Secret:     JWTSecret,
		AccessTTL:  time.Hour,
		RefreshTTL: 720 * time.Hour,
		Issuer:     "furtrax-test",
	})

	// Real ws.Hub instances (in-process, no Redis) for chat + notify.
	h.ChatHub = ws.NewHub(logger, 30*time.Second)
	h.NotifyHub = ws.NewHub(logger, 30*time.Second)

	// Wire services with in-memory repos. Use NewServiceWithHasher for auth
	// + user so we can inject a fast plaintext hasher (bcrypt is slow in tests).
	plainHasher := &plaintextHasher{}
	h.AuthSvc = auth.NewServiceWithHasher(h.AuthRepo, h.jwt, h.VCode, plainHasher, "fb-app-id", "fb-app-secret", "google-client-id")
	h.UserSvc = user.NewServiceWithHasherAndVCode(h.UserRepo, &secpassHasherAdapter{h: plaintextHasher{}}, h.VCode)
	h.PetSvc = pet.NewServiceWithVCode(h.PetRepo, h.VCode, h.UserSvc)
	h.LostPetSvc = lostpet.NewServiceWithPetVerifier(h.LostPetRepo, petVerifierAdapter{svc: h.PetSvc})
	h.DeviceSvc = device.NewServiceWithVCode(h.DeviceRepo, h.VCode, deviceUserLookup{repo: h.UserRepo})
	h.SocialSvc = social.NewService(h.SocialRepo)
	h.ChatSvc = chat.NewService(h.ChatRepo, h.ChatHub)
	h.NotifySvc = notify.NewService(h.NotifyRepo, h.FCM, h.NotifyHub)
	h.UploadSvc = upload.NewService(h.UploadStore, upload.Config{
		UploadDir: "./uploads", BaseURL: "",
		URLSecret: "test-upload-url-secret",
	})
	h.SmsSvc = sms.NewServiceWithEmail(&stubSMSSender{}, &stubEmailSender{}, h.VCode, &stubLimiter{}, sms.RateLimits{
		PerTargetCooldown: 0, // no cooldown in tests
		PerTargetDaily:    1000,
		PerIPDaily:        10000,
	}, logger)

	// Use the exact production router topology.
	h.Router = app.NewRouter(app.Deps{
		Logger:             logger,
		SignSecret:         SignSecret,
		AuthVerifier:       authVerifierAdapter{svc: h.AuthSvc},
		UploadDir:          "./uploads",
		UploadURLSecret:    "test-upload-url-secret",
		UploadLegacyPublic: false,
		RateLimiter:        limiter,
		AuthRateLimit:      authRateLimit,
		PublicWrites: []app.Mounter{
			auth.NewHandler(h.AuthSvc, logger, stubLimiter{}, auth.DefaultLoginPolicy),
			sms.NewHandler(h.SmsSvc, logger, false),
		},
		PublicReads: []app.Mounter{
			zone.NewHandler(h.ZoneRepo, logger),
			breed.NewHandler(h.BreedRepo, logger),
			avatar.NewHandler(h.AvatarRepo, logger),
			sn.NewHandler("https://tag.example.com", logger),
		},
		Authenticated: []app.Mounter{
			user.NewHandler(h.UserSvc, h.SmsSvc, false, logger),
			pet.NewHandler(h.PetSvc, logger),
			lostpet.NewHandler(h.LostPetSvc, logger),
			device.NewHandler(h.DeviceSvc, logger),
			social.NewHandler(h.SocialSvc, logger),
			chat.NewHandler(h.ChatSvc, logger),
			notify.NewHandler(h.NotifySvc, logger),
			userconfig.NewHandler(h.ConfigRepo, logger),
		},
		AuthenticatedUnsigned: []app.Mounter{
			upload.NewHandler(h.UploadSvc, logger),
		},
	})
	h.server = httptest.NewServer(h.Router)
	return h
}

// Close shuts down the test server.
func (h *Harness) Close() { h.server.Close() }

// BaseURL returns the httptest server URL (no trailing slash).
func (h *Harness) BaseURL() string { return h.server.URL }

// TokenFor issues a real access+refresh JWT pair for the given userID.
// The access token can be used as the Bearer credential in DoSigned.
func (h *Harness) TokenFor(userID int64) (access, refresh string) {
	access, _ = h.jwt.IssueAccessToken(strconv.FormatInt(userID, 10))
	refresh, _ = h.jwt.IssueRefreshToken(strconv.FormatInt(userID, 10))
	return access, refresh
}

// Sign computes hex(hmac_md5(SignSecret, body)) for a request body.
// Mirrors the FC-Sign scheme documented in API.md §概述.
func (h *Harness) Sign(body []byte) string {
	mac := hmac.New(md5.New, []byte(SignSecret))
	mac.Write(body)
	return hex.EncodeToString(mac.Sum(nil))
}

// Do sends an HTTP request to the test server. It does NOT sign or
// authenticate — use DoSigned for that. The path should include the leading
// slash and any query string (e.g. "/v1/lost_pets?lo=1&la=2").
func (h *Harness) Do(method, path string, body io.Reader) (*http.Response, error) {
	req, err := http.NewRequest(method, h.server.URL+path, body)
	if err != nil {
		return nil, err
	}
	return h.server.Client().Do(req)
}

// DoSigned sends a request with a JSON body, auto-signing it with FC-Sign
// and attaching a Bearer access token for userID. This is the primary helper
// for tests hitting protected write endpoints.
func (h *Harness) DoSigned(t *testing.T, method, path string, body interface{}, userID int64) (*http.Response, []byte) {
	t.Helper()
	var bodyReader io.Reader
	var bodyBytes []byte
	if body != nil {
		bodyBytes, _ = json.Marshal(body)
		bodyReader = bytes.NewReader(bodyBytes)
	}
	req, err := http.NewRequest(method, h.server.URL+path, bodyReader)
	if err != nil {
		t.Fatalf("NewRequest: %v", err)
	}
	// FC-Sign is required on ALL write methods (POST/PUT/DELETE/PATCH) per
	// SignMiddleware. Sign even when body is nil/empty so DELETE works.
	isWrite := method != http.MethodGet && method != http.MethodHead
	if isWrite {
		req.Header.Set("Content-Type", "application/json")
		req.Header.Set("FC-Sign", h.Sign(bodyBytes))
	}
	if userID != 0 {
		access, _ := h.TokenFor(userID)
		req.Header.Set("Authorization", "Bearer "+access)
	}
	resp, err := h.server.Client().Do(req)
	if err != nil {
		t.Fatalf("Do: %v", err)
	}
	respBody, _ := io.ReadAll(resp.Body)
	resp.Body.Close()
	return resp, respBody
}

// DoPublic sends a request to a public (unauthenticated) endpoint. For write
// methods (POST/PUT/DELETE) the body is auto-signed; for GET it is sent
// unsigned. No Authorization header is attached.
func (h *Harness) DoPublic(t *testing.T, method, path string, body interface{}) (*http.Response, []byte) {
	t.Helper()
	var bodyReader io.Reader
	var bodyBytes []byte
	if body != nil {
		bodyBytes, _ = json.Marshal(body)
		bodyReader = bytes.NewReader(bodyBytes)
	}
	req, err := http.NewRequest(method, h.server.URL+path, bodyReader)
	if err != nil {
		t.Fatalf("NewRequest: %v", err)
	}
	if body != nil {
		req.Header.Set("Content-Type", "application/json")
		// Sign writes even on public routes (SignMiddleware is in the chain).
		if method != http.MethodGet && method != http.MethodHead {
			req.Header.Set("FC-Sign", h.Sign(bodyBytes))
		}
	}
	resp, err := h.server.Client().Do(req)
	if err != nil {
		t.Fatalf("Do: %v", err)
	}
	respBody, _ := io.ReadAll(resp.Body)
	resp.Body.Close()
	return resp, respBody
}

// DecodeStandard decodes a StandardResponse envelope from respBody.
func DecodeStandard(t *testing.T, body []byte) (code int, reason, message string, data json.RawMessage) {
	t.Helper()
	var env struct {
		Code    int             `json:"code"`
		Reason  string          `json:"reason"`
		Message string          `json:"message"`
		Data    json.RawMessage `json:"data"`
	}
	if err := json.Unmarshal(body, &env); err != nil {
		t.Fatalf("decode StandardResponse: %v\nbody: %s", err, string(body))
	}
	return env.Code, env.Reason, env.Message, env.Data
}

// MustOK asserts the response is 200 with a success envelope, and returns
// the Data field decoded into out (out may be nil to skip decoding).
func (h *Harness) MustOK(t *testing.T, resp *http.Response, body []byte, out interface{}) json.RawMessage {
	t.Helper()
	if resp.StatusCode != http.StatusOK {
		t.Fatalf("expected 200, got %d\nbody: %s", resp.StatusCode, string(body))
	}
	_, reason, _, data := DecodeStandard(t, body)
	if reason != "OK" {
		t.Fatalf("expected reason=OK, got %q\nbody: %s", reason, string(body))
	}
	if out != nil {
		if err := json.Unmarshal(data, out); err != nil {
			t.Fatalf("decode data into %T: %v\nraw: %s", out, err, string(data))
		}
	}
	return data
}

// MustError asserts the response has the given HTTP status and reason token.
func (h *Harness) MustError(t *testing.T, wantStatus int, wantReason string, resp *http.Response, body []byte) {
	t.Helper()
	if resp.StatusCode != wantStatus {
		t.Fatalf("expected status %d, got %d\nbody: %s", wantStatus, resp.StatusCode, string(body))
	}
	_, reason, _, _ := DecodeStandard(t, body)
	if !strings.Contains(reason, wantReason) {
		t.Fatalf("expected reason containing %q, got %q\nbody: %s", wantReason, reason, string(body))
	}
}

// ---- adapters (mirror cmd/api/main.go) ----

// bytesReader is a tiny helper that wraps a []byte as an io.Reader for the
// raw Do helper (used by tests that need to send an unsigned body).
func bytesReader(b []byte) *bytes.Reader { return bytes.NewReader(b) }

// itoa is a test-friendly int64→string helper for URL construction.
func itoa(id int64) string { return strconv.FormatInt(id, 10) }

// nowEpoch returns the current Unix timestamp (seconds) — used by tests that
// seed GPS/track data with timestamps the service's duration filter won't
// exclude.
func nowEpoch() int64 { return time.Now().Unix() }

type authVerifierAdapter struct{ svc auth.Service }

func (a authVerifierAdapter) VerifyAccessToken(ctx context.Context, token string) (string, error) {
	return a.svc.VerifyAccessToken(ctx, token)
}

type petVerifierAdapter struct{ svc pet.Service }

func (a petVerifierAdapter) VerifyOwnership(ctx context.Context, userID, petID int64) error {
	return a.svc.VerifyOwnership(ctx, userID, petID)
}

type deviceUserLookup struct{ repo *MemUserRepo }

func (d deviceUserLookup) ContactTarget(ctx context.Context, userID int64) (string, error) {
	prof, err := d.repo.GetByID(ctx, userID)
	if err != nil {
		return "", err
	}
	if prof.Email != "" {
		return prof.Email, nil
	}
	return prof.Phone, nil
}

type wsHubAdapter struct{ h *ws.Hub }

func (a wsHubAdapter) SendToUser(ctx context.Context, userID string, data []byte) int {
	return a.h.SendToUser(ctx, userID, data)
}

// chatHubAdapter adapts *ws.Hub to chat.Hub (chat.Conn variant).
type chatHubAdapter struct{ h *ws.Hub }

func (a chatHubAdapter) SendToUser(ctx context.Context, userID string, data []byte) int {
	return a.h.SendToUser(ctx, userID, data)
}
func (a chatHubAdapter) Register(userID string, c chat.Conn) bool {
	return a.h.Register(userID, chatWSConnAdapter{c})
}
func (a chatHubAdapter) Unregister(userID string, c chat.Conn) {
	a.h.Unregister(userID, chatWSConnAdapter{c})
}

type chatWSConnAdapter struct{ c chat.Conn }

func (w chatWSConnAdapter) Send(ctx context.Context, data []byte) error {
	return w.c.Send(ctx, data)
}
func (w chatWSConnAdapter) Close(code int, reason string) error {
	return w.c.Close(code, reason)
}

// notifyHubAdapter adapts *ws.Hub to notify.Hub (notify.Conn variant).
type notifyHubAdapter struct{ h *ws.Hub }

func (a notifyHubAdapter) SendToUser(ctx context.Context, userID string, data []byte) int {
	return a.h.SendToUser(ctx, userID, data)
}
func (a notifyHubAdapter) Register(userID string, c notify.Conn) bool {
	return a.h.Register(userID, notifyWSConnAdapter{c})
}
func (a notifyHubAdapter) Unregister(userID string, c notify.Conn) {
	a.h.Unregister(userID, notifyWSConnAdapter{c})
}

type notifyWSConnAdapter struct{ c notify.Conn }

func (w notifyWSConnAdapter) Send(ctx context.Context, data []byte) error {
	return w.c.Send(ctx, data)
}
func (w notifyWSConnAdapter) Close(code int, reason string) error {
	return w.c.Close(code, reason)
}

// plaintextHasher is a fast, insecure PasswordHasher for tests. It stores
// the password verbatim so Verify is a simple string compare. bcrypt is
// intentionally avoided to keep tests fast.
type plaintextHasher struct{}

func (plaintextHasher) Hash(password string) (string, error) { return password, nil }
func (plaintextHasher) Verify(hashed, password string) error {
	if hashed != password {
		return auth.ErrInvalidCredentials
	}
	return nil
}

// secpassHasherAdapter wraps a plaintextHasher to satisfy secpass.Hasher
// (used by user.Service). It maps the auth.ErrInvalidCredentials back to
// secpass.ErrMismatch so the user service sees the expected error.
type secpassHasherAdapter struct{ h plaintextHasher }

func (a secpassHasherAdapter) Hash(password string) (string, error) { return a.h.Hash(password) }
func (a secpassHasherAdapter) Verify(hashed, password string) error {
	if err := a.h.Verify(hashed, password); err != nil {
		return secpass.ErrMismatch
	}
	return nil
}
