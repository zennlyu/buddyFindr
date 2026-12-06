package user

import (
	"errors"
	"net/http"
	"strconv"

	"github.com/go-chi/chi/v5"
	"github.com/go-playground/validator/v10"
	"log/slog"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// Handler wires user HTTP endpoints. All routes require auth; the handler
// reads the authenticated userID from ctx (修复问题1).
type Handler struct {
	svc    Service
	v      *validator.Validate
	logger *slog.Logger
}

// NewHandler constructs the user handler.
func NewHandler(svc Service, logger *slog.Logger) *Handler {
	return &Handler{svc: svc, v: validator.New(), logger: logger}
}

// Mount registers user routes on an authenticated sub-router.
func (h *Handler) Mount(r chi.Router) {
	r.Get("/v1/user/{userid}", h.getProfile)
	r.Put("/v1/user/{userid}", h.updateProfile)
	r.Put("/v1/user/{userid}/pwd", h.updatePassword)
	r.Put("/v1/user/{userid}/wifi", h.updateWifi)
	r.Put("/v1/user/{userid}/hotspot", h.updateHotspot)
	r.Delete("/v1/user/{userid}", h.deleteAccount)
	r.Put("/v1/fcm_token", h.updateFCMToken)
}

type updateProfileReq struct {
	Name     *string `json:"name" validate:"omitempty,max=64"`
	Avt      *string `json:"avt"`
	Phone    *string `json:"phone"`
	Email    *string `json:"email" validate:"omitempty,email"`
	Birthday *string `json:"birthday"`
	Zone     *string `json:"zone"`
}

type updatePasswordReq struct {
	OldPwd string `json:"old_pwd" validate:"required"`
	NewPwd string `json:"new_pwd" validate:"required,min=6"`
}

type updateFCMTokenReq struct {
	PID      string `json:"pid" validate:"required"`
	Platform int    `json:"platform" validate:"oneof=1 2"`
	Token    string `json:"fcm_token"`
}

type updateWifiReq struct {
	Wifis []Hotspot `json:"wifis" validate:"required,max=3,dive"`
	CID   string    `json:"cid"`
}

type updateHotspotReq struct {
	Hotspots []Hotspot `json:"hotspots" validate:"required,max=3,dive"`
}

func (h *Handler) getProfile(w http.ResponseWriter, r *http.Request) {
	targetID, err := parseUserID(chi.URLParam(r, "userid"))
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	// 修复问题1: 取真实 userID from ctx，绝不硬编码 1。
	requesterID := httpserver.UserIDFromContext(r.Context())
	reqID, _ := strconv.ParseInt(requesterID, 10, 64)

	prof, err := h.svc.GetProfile(r.Context(), reqID, targetID)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, prof)
}

func (h *Handler) updateProfile(w http.ResponseWriter, r *http.Request) {
	targetID, err := parseUserID(chi.URLParam(r, "userid"))
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	// 修复问题7: 仅本人可改自己的资料。
	requesterID := httpserver.UserIDFromContext(r.Context())
	reqID, _ := strconv.ParseInt(requesterID, 10, 64)
	if reqID != targetID {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrForbidden)
		return
	}

	var req updateProfileReq
	if err := httpserver.DecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	params := UpdateProfileParams(req)
	prof, err := h.svc.UpdateProfile(r.Context(), targetID, params)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, prof)
}

func (h *Handler) updatePassword(w http.ResponseWriter, r *http.Request) {
	targetID, err := parseUserID(chi.URLParam(r, "userid"))
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	requesterID := httpserver.UserIDFromContext(r.Context())
	reqID, _ := strconv.ParseInt(requesterID, 10, 64)
	if reqID != targetID {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrForbidden)
		return
	}
	var req updatePasswordReq
	if err := httpserver.DecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	if err := h.svc.UpdatePassword(r.Context(), targetID, req.OldPwd, req.NewPwd); err != nil {
		// Map authz failures to 401; everything else 500.
		if errors.Is(err, ErrInvalidCredentials) || errors.Is(err, ErrNoPassword) {
			httpserver.RespondError(w, r, h.logger, httpserver.ErrUnauthorized)
			return
		}
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

func (h *Handler) updateFCMToken(w http.ResponseWriter, r *http.Request) {
	requesterID := httpserver.UserIDFromContext(r.Context())
	reqID, err := strconv.ParseInt(requesterID, 10, 64)
	if err != nil || reqID == 0 {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrUnauthorized)
		return
	}
	var req updateFCMTokenReq
	if err := httpserver.DecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	params := FCMTokenParams{PID: req.PID, Platform: req.Platform, Token: req.Token}
	if err := h.svc.UpdateFCMToken(r.Context(), reqID, params); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

func (h *Handler) deleteAccount(w http.ResponseWriter, r *http.Request) {
	targetID, err := parseUserID(chi.URLParam(r, "userid"))
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	requesterID := httpserver.UserIDFromContext(r.Context())
	reqID, _ := strconv.ParseInt(requesterID, 10, 64)
	if reqID != targetID {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrForbidden)
		return
	}
	vcode := r.URL.Query().Get("vcode")
	if err := h.svc.DeleteAccount(r.Context(), targetID, vcode); err != nil {
		// Map vcode failures to 401; everything else 500.
		if errors.Is(err, ErrInvalidVCode) {
			httpserver.RespondError(w, r, h.logger, httpserver.ErrUnauthorized)
			return
		}
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

// updateWifi implements PUT /v1/user/{userid}/wifi.
// 修复问题1: path userid == ctx.userID. 最多 3 个 wifi，每次覆盖。
func (h *Handler) updateWifi(w http.ResponseWriter, r *http.Request) {
	targetID, err := parseUserID(chi.URLParam(r, "userid"))
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	requesterID := httpserver.UserIDFromContext(r.Context())
	reqID, _ := strconv.ParseInt(requesterID, 10, 64)
	if reqID != targetID {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrForbidden)
		return
	}
	var req updateWifiReq
	if err := httpserver.DecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	params := UpdateWifiParams{Wifis: req.Wifis, CID: req.CID}
	if err := h.svc.UpdateWifi(r.Context(), targetID, params); err != nil {
		if errors.Is(err, ErrTooManyEntries) {
			httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
			return
		}
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

// updateHotspot implements PUT /v1/user/{userid}/hotspot.
// 修复问题1: path userid == ctx.userID. 最多 3 个热点，每次覆盖。
func (h *Handler) updateHotspot(w http.ResponseWriter, r *http.Request) {
	targetID, err := parseUserID(chi.URLParam(r, "userid"))
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	requesterID := httpserver.UserIDFromContext(r.Context())
	reqID, _ := strconv.ParseInt(requesterID, 10, 64)
	if reqID != targetID {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrForbidden)
		return
	}
	var req updateHotspotReq
	if err := httpserver.DecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	params := UpdateHotspotParams{Hotspots: req.Hotspots}
	if err := h.svc.UpdateHotspot(r.Context(), targetID, params); err != nil {
		if errors.Is(err, ErrTooManyEntries) {
			httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
			return
		}
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

func parseUserID(s string) (int64, error) {
	return strconv.ParseInt(s, 10, 64)
}
