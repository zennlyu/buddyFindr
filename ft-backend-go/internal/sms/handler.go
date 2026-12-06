package sms

import (
	"net/http"
	"strconv"

	"github.com/go-chi/chi/v5"
	"github.com/go-playground/validator/v10"
	"log/slog"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// Handler wires SMS HTTP endpoints. These are PUBLIC (no auth) so the rate
// limiter is the primary abuse protection (修复问题6).
type Handler struct {
	svc    Service
	v      *validator.Validate
	logger *slog.Logger
}

// NewHandler constructs the SMS handler.
func NewHandler(svc Service, logger *slog.Logger) *Handler {
	return &Handler{svc: svc, v: validator.New(), logger: logger}
}

// Mount registers SMS routes (public, no auth middleware).
func (h *Handler) Mount(r chi.Router) {
	r.Post("/v1/sms/send", h.sendSMS)
	r.Post("/v1/sms/vcode", h.sendSMSVCode)
	r.Post("/v1/vcode/register", h.sendEmailRegister)
	r.Post("/v1/vcode/login", h.sendEmailLogin)
	r.Post("/v1/vcode/reset_user_pwd", h.sendEmailReset)
}

type sendSMSReq struct {
	Zone  string `json:"zone" validate:"required"`
	Phone string `json:"phone" validate:"required"`
	PID   string `json:"pid" validate:"required"`
	Lang  string `json:"lang"`
}

type sendEmailReq struct {
	Email string `json:"email" validate:"required,email"`
	PID   string `json:"pid" validate:"required"`
}

func (h *Handler) sendSMS(w http.ResponseWriter, r *http.Request) {
	h.sendSMSCode(w, r)
}

func (h *Handler) sendSMSVCode(w http.ResponseWriter, r *http.Request) {
	h.sendSMSCode(w, r)
}

func (h *Handler) sendSMSCode(w http.ResponseWriter, r *http.Request) {
	var req sendSMSReq
	if err := httpserver.DecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	target := req.Zone + req.Phone
	ip := clientIP(r)
	if err := h.svc.SendVCode(r.Context(), target, ip); err != nil {
		httpserver.RespondError(w, r, h.logger,
			httpserver.NewAppError(http.StatusTooManyRequests, "RATE_LIMITED", err.Error(), err))
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

func (h *Handler) sendEmailRegister(w http.ResponseWriter, r *http.Request) {
	h.sendEmail(w, r)
}

func (h *Handler) sendEmailLogin(w http.ResponseWriter, r *http.Request) {
	h.sendEmail(w, r)
}

func (h *Handler) sendEmailReset(w http.ResponseWriter, r *http.Request) {
	h.sendEmail(w, r)
}

func (h *Handler) sendEmail(w http.ResponseWriter, r *http.Request) {
	var req sendEmailReq
	if err := httpserver.DecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	ip := clientIP(r)
	if err := h.svc.SendVCode(r.Context(), req.Email, ip); err != nil {
		httpserver.RespondError(w, r, h.logger,
			httpserver.NewAppError(http.StatusTooManyRequests, "RATE_LIMITED", err.Error(), err))
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

// clientIP extracts the client IP, honoring X-Forwarded-For / X-Real-IP.
func clientIP(r *http.Request) string {
	if ip := r.Header.Get("X-Real-IP"); ip != "" {
		return ip
	}
	if ip := r.Header.Get("X-Forwarded-For"); ip != "" {
		return ip
	}
	host := r.RemoteAddr
	for i := len(host) - 1; i >= 0; i-- {
		if host[i] == ':' {
			return host[:i]
		}
	}
	return host
}

// decodeJSON is defined in dto.go as smsDecodeJSON.

// guard against unused strconv import (used in helpers elsewhere).
var _ = strconv.Itoa
