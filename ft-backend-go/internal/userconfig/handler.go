package userconfig

import (
	"net/http"

	"github.com/go-chi/chi/v5"
	"github.com/go-playground/validator/v10"
	"log/slog"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// Handler wires config HTTP endpoints.
// /v1/conf/{userid} routes require auth and enforce path userid == ctx userID
// (修复问题1: 越权防护)。
type Handler struct {
	repo   Repository
	v      *validator.Validate
	logger *slog.Logger
}

// NewHandler constructs the config handler. There is no service layer: the
// endpoints are thin reads/writes with ownership checks in the handler (the
// same shape as zone/breed/avatar).
func NewHandler(repo Repository, logger *slog.Logger) *Handler {
	return &Handler{repo: repo, v: validator.New(), logger: logger}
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
	uid, err := httpserver.PathID(r, "userid")
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	// 修复问题1: 仅本人可查自己的配置。
	if !isSelf(r, uid) {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrForbidden)
		return
	}
	cfg, err := h.repo.GetUserConfig(r.Context(), uid)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, cfg)
}

func (h *Handler) updateUserConf(w http.ResponseWriter, r *http.Request) {
	uid, err := httpserver.PathID(r, "userid")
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
	if err := h.repo.UpdateUserConfig(r.Context(), uid, cfg); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

// isSelf reports whether the authenticated user matches the path userid.
func isSelf(r *http.Request, targetID int64) bool {
	return httpserver.UserIDFromRequest(r) == targetID
}
