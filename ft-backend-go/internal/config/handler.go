package config

import (
	"net/http"
	"strconv"

	"github.com/go-chi/chi/v5"
	"github.com/go-playground/validator/v10"
	"log/slog"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// Handler wires config HTTP endpoints.
// /v1/conf/{userid} routes require auth and enforce path userid == ctx userID
// (修复问题1: 越权防护)。
type Handler struct {
	svc    Service
	v      *validator.Validate
	logger *slog.Logger
}

// NewHandler constructs the config handler.
func NewHandler(svc Service, logger *slog.Logger) *Handler {
	return &Handler{svc: svc, v: validator.New(), logger: logger}
}

// Mount registers config routes.
// /v1/zones, /v1/avatars, /v1/breeds are owned by their dedicated modules
// (internal/{zone,avatar,breed}) which mount public, contract-shaped endpoints.
// Here we only mount the authenticated /v1/conf/{userid} pair.
func (h *Handler) Mount(r chi.Router) {
	r.Get("/v1/conf/{userid}", h.getUserConf)
	r.Put("/v1/conf/{userid}", h.updateUserConf)
}

type updateUserConfReq struct {
	Lang        string `json:"lang" validate:"required,oneof=en_US zh_CN"`
	Measure     int    `json:"measure" validate:"oneof=0 1"`
	RecvOffical int    `json:"recv_offical" validate:"oneof=0 1"`
	RecvChat    int    `json:"recv_chat" validate:"oneof=0 1"`
}

func (h *Handler) getUserConf(w http.ResponseWriter, r *http.Request) {
	uid, err := parsePathUserID(r)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	// 修复问题1: 仅本人可查自己的配置。
	if !isSelf(r, uid) {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrForbidden)
		return
	}
	cfg, err := h.svc.GetUserConfig(r.Context(), uid)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, cfg)
}

func (h *Handler) updateUserConf(w http.ResponseWriter, r *http.Request) {
	uid, err := parsePathUserID(r)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	// 修复问题1: 仅本人可改自己的配置。
	if !isSelf(r, uid) {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrForbidden)
		return
	}
	var req updateUserConfReq
	if err := httpserver.DecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	cfg := UserConfig{
		Lang:        req.Lang,
		Measure:     req.Measure,
		RecvOffical: req.RecvOffical,
		RecvChat:    req.RecvChat,
	}
	if err := h.svc.UpdateUserConfig(r.Context(), uid, cfg); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

// parsePathUserID parses the {userid} path param into an int64.
func parsePathUserID(r *http.Request) (int64, error) {
	return strconv.ParseInt(chi.URLParam(r, "userid"), 10, 64)
}

// isSelf reports whether the authenticated user (from ctx) matches the path
// userid. 修复问题1: 防止越权读写他人配置。
func isSelf(r *http.Request, targetID int64) bool {
	s := httpserver.UserIDFromContext(r.Context())
	id, err := strconv.ParseInt(s, 10, 64)
	if err != nil {
		return false
	}
	return id == targetID
}
