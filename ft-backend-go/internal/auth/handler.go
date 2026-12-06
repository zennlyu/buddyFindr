package auth

import (
	"context"
	"encoding/json"
	"net/http"
	"strings"
	"time"

	"github.com/go-chi/chi/v5"
	"github.com/go-playground/validator/v10"
	"log/slog"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// Handler wires auth HTTP endpoints onto a chi router.
// 修复问题8: DTOs carry validator tags; handlers validate before calling service.
type Handler struct {
	svc      Service
	v        *validator.Validate
	logger   *slog.Logger
	attempts AttemptLimiter
	policy   LoginPolicy
}

// AttemptLimiter tracks password-login attempts per account. Implemented by
// pkg/ratelimit.TokenBucket.
type AttemptLimiter interface {
	Allow(ctx context.Context, key string, limit int, window time.Duration) (bool, error)
	Reset(ctx context.Context, key string) error
}

// LoginPolicy is the per-account password-login lockout policy.
type LoginPolicy struct {
	MaxAttempts int
	Window      time.Duration
}

// DefaultLoginPolicy is used when the caller passes a zero policy.
var DefaultLoginPolicy = LoginPolicy{MaxAttempts: 10, Window: 15 * time.Minute}

// NewHandler constructs the auth handler. attempts may be nil (lockout off).
func NewHandler(svc Service, logger *slog.Logger, attempts AttemptLimiter, policy LoginPolicy) *Handler {
	if policy.MaxAttempts <= 0 || policy.Window <= 0 {
		policy = DefaultLoginPolicy
	}
	return &Handler{
		svc:      svc,
		v:        validator.New(),
		logger:   logger,
		attempts: attempts,
		policy:   policy,
	}
}

// Mount aliases Register so the composition root can treat every domain
// handler uniformly (see internal/app.Mounter).
func (h *Handler) Mount(r chi.Router) { h.Register(r) }

// Register mounts auth routes (public, no auth middleware).
// All L2 endpoints from the OpenAPI contract:
//
//	check_email, check_user, register, login/vcode, login, sms/login,
//	third_login, refresh, reset_user_pwd
func (h *Handler) Register(r chi.Router) {
	r.Post("/v1/check_email", h.checkEmail)
	r.Post("/v1/check_phone", h.checkPhone)
	r.Post("/v1/check_user", h.checkUser)
	r.Post("/v1/register", h.register)
	r.Post("/v1/login/vcode", h.loginVCode)
	r.Post("/v1/login", h.loginPassword)
	r.Post("/v1/sms/login", h.smsLogin)
	r.Post("/v1/third_login", h.thirdLogin)
	r.Post("/v1/refresh", h.refresh)
	r.Post("/v1/reset_user_pwd", h.resetUserPwd)
}

// ---- DTOs (问题8: validation tags) ----
// VCode length: 6 digits per the L1-L2 spec (生成 6 位随机数字).

type checkEmailReq struct {
	Email string `json:"email" validate:"required,email"`
	PID   string `json:"pid" validate:"required"`
}

type checkPhoneReq struct {
	Zone  string `json:"zone" validate:"required"`
	Phone string `json:"phone" validate:"required"`
	PID   string `json:"pid" validate:"required"`
}

type checkUserReq struct {
	User string `json:"user" validate:"required"`
	PID  string `json:"pid" validate:"required"`
}

type registerReq struct {
	Email string `json:"email" validate:"required,email"`
	VCode string `json:"vcode" validate:"required,len=6"`
	PID   string `json:"pid" validate:"required"`
}

type loginVCodeReq struct {
	Email string `json:"email" validate:"required,email"`
	VCode string `json:"vcode" validate:"required,len=6"`
	PID   string `json:"pid" validate:"required"`
}

type loginPasswordReq struct {
	User string `json:"user" validate:"required"`
	Pwd  string `json:"pwd" validate:"required,min=6"`
	PID  string `json:"pid" validate:"required"`
}

type smsLoginReq struct {
	Zone  string `json:"zone" validate:"required"`
	Phone string `json:"phone" validate:"required"`
	VCode string `json:"vcode" validate:"required,len=6"`
	PID   string `json:"pid" validate:"required"`
}

type thirdLoginReq struct {
	ThirdAccessToken string `json:"third_access_token" validate:"required"`
	Channel          int    `json:"channel" validate:"required,oneof=1 2"`
	Avt              string `json:"avt"`
	PID              string `json:"pid" validate:"required"`
}

type refreshReq struct {
	UserID       string `json:"userid" validate:"required"`
	RefreshToken string `json:"refresh_token" validate:"required"`
	ClientVer    string `json:"client_ver"`
	PID          string `json:"pid" validate:"required"`
}

type resetUserPwdReq struct {
	Email string `json:"email" validate:"required,email"`
	VCode string `json:"vcode" validate:"required,len=6"`
	Pwd   string `json:"pwd" validate:"required,min=6"`
}

// ---- Handlers ----

// checkEmail returns {ok: bool} indicating whether the email is available.
func (h *Handler) checkEmail(w http.ResponseWriter, r *http.Request) {
	var req checkEmailReq
	if err := h.decode(r, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	ok, err := h.svc.CheckEmail(r.Context(), req.Email)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": ok})
}

// checkPhone returns 200 when the phone is available, 400 when already used.
func (h *Handler) checkPhone(w http.ResponseWriter, r *http.Request) {
	var req checkPhoneReq
	if err := h.decode(r, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	available, err := h.svc.CheckPhone(r.Context(), req.Zone+req.Phone)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	if !available {
		httpserver.RespondError(w, r, h.logger, httpserver.NewAppError(
			http.StatusBadRequest, "PHONE_EXISTS", "phone already registered", nil))
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

// checkUser returns {ok: bool} indicating whether the user ID is available.
func (h *Handler) checkUser(w http.ResponseWriter, r *http.Request) {
	var req checkUserReq
	if err := h.decode(r, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	ok, err := h.svc.CheckUser(r.Context(), req.User)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": ok})
}

func (h *Handler) register(w http.ResponseWriter, r *http.Request) {
	var req registerReq
	if err := h.decode(r, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	pair, err := h.svc.RegisterWithEmail(r.Context(), req.Email, req.VCode)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, pair)
}

func (h *Handler) loginVCode(w http.ResponseWriter, r *http.Request) {
	var req loginVCodeReq
	if err := h.decode(r, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	pair, err := h.svc.LoginWithVCode(r.Context(), req.Email, req.VCode)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, pair)
}

func (h *Handler) loginPassword(w http.ResponseWriter, r *http.Request) {
	var req loginPasswordReq
	if err := h.decode(r, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	key := "login:" + strings.ToLower(strings.TrimSpace(req.User))
	if h.attempts != nil {
		allowed, err := h.attempts.Allow(r.Context(), key, h.policy.MaxAttempts, h.policy.Window)
		if err != nil {
			h.logger.Warn("login attempt limiter error", slog.Any("err", err))
		} else if !allowed {
			httpserver.RespondError(w, r, h.logger, httpserver.NewAppError(
				http.StatusTooManyRequests, "ACCOUNT_LOCKED",
				"too many failed login attempts; try again later", nil))
			return
		}
	}
	pair, err := h.svc.LoginWithPassword(r.Context(), req.User, req.Pwd)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrUnauthorized)
		return
	}
	if h.attempts != nil {
		_ = h.attempts.Reset(r.Context(), key)
	}
	httpserver.RespondOK(w, pair)
}

func (h *Handler) smsLogin(w http.ResponseWriter, r *http.Request) {
	var req smsLoginReq
	if err := h.decode(r, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	pair, err := h.svc.LoginWithPhone(r.Context(), req.Zone, req.Phone, req.VCode)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, pair)
}

func (h *Handler) thirdLogin(w http.ResponseWriter, r *http.Request) {
	var req thirdLoginReq
	if err := h.decode(r, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	pair, err := h.svc.LoginWithThirdParty(r.Context(), ThirdPartyChannel(req.Channel), req.ThirdAccessToken, req.Avt, req.PID)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, pair)
}

func (h *Handler) refresh(w http.ResponseWriter, r *http.Request) {
	var req refreshReq
	if err := h.decode(r, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	pair, err := h.svc.Refresh(r.Context(), req.UserID, req.RefreshToken)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrUnauthorized)
		return
	}
	httpserver.RespondOK(w, pair)
}

// resetUserPwd sets a new password after verifying the email vcode.
// 修复问题: bcrypt.GenerateFromPassword 哈希新密码。
func (h *Handler) resetUserPwd(w http.ResponseWriter, r *http.Request) {
	var req resetUserPwdReq
	if err := h.decode(r, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	if err := h.svc.ResetPassword(r.Context(), req.Email, req.VCode, req.Pwd); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

// decode reads + validates the JSON body. Returns an AppError on failure.
func (h *Handler) decode(r *http.Request, dst interface{}) error {
	if err := json.NewDecoder(r.Body).Decode(dst); err != nil {
		return httpserver.ErrBadRequest
	}
	if err := h.v.Struct(dst); err != nil {
		return httpserver.NewAppError(http.StatusBadRequest, "VALIDATION_FAILED", err.Error(), err)
	}
	return nil
}
