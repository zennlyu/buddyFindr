package lostpet

import (
	"errors"
	"net/http"
	"strconv"

	"github.com/go-chi/chi/v5"
	"github.com/go-playground/validator/v10"
	"log/slog"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// Handler wires lost-pet HTTP endpoints. Routes require auth.
type Handler struct {
	svc    Service
	v      *validator.Validate
	logger *slog.Logger
}

// NewHandler constructs the lost-pet handler.
func NewHandler(svc Service, logger *slog.Logger) *Handler {
	return &Handler{svc: svc, v: validator.New(), logger: logger}
}

// Mount registers lost-pet routes on an authenticated sub-router.
func (h *Handler) Mount(r chi.Router) {
	r.Post("/v1/lost", h.publish)
	r.Get("/v1/lost/{pet_id}", h.get)
	r.Put("/v1/lost/{pet_id}/is_lost", h.setLostStatus)
	r.Delete("/v1/lost/{pet_id}", h.delete)
	r.Get("/v1/lost_pets", h.listByUser)
	r.Get("/v1/neighbours/lost_pets", h.listNearby)
	// Lost-collection endpoints (修复问题1: userid == ctx.userID).
	r.Post("/v1/lost_collection", h.collect)
	r.Delete("/v1/lost_collection/{userid}/{pet_id}", h.uncollect)
	r.Get("/v1/lost_collection/{userid}", h.listCollections)
}

func (h *Handler) publish(w http.ResponseWriter, r *http.Request) {
	uid := httpserver.UserIDFromRequest(r)
	var req PublishParams
	if err := httpserver.DecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	_, err := h.svc.Publish(r.Context(), uid, req)
	if err != nil {
		// Map domain ErrForbidden → 403 so callers see the right status.
		if errors.Is(err, ErrForbidden) {
			httpserver.RespondError(w, r, h.logger, httpserver.ErrForbidden)
			return
		}
		if errors.Is(err, ErrNotFound) {
			httpserver.RespondError(w, r, h.logger, httpserver.ErrNotFound)
			return
		}
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

func (h *Handler) get(w http.ResponseWriter, r *http.Request) {
	petID, err := httpserver.PathID(r, "pet_id")
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	lp, err := h.svc.Get(r.Context(), petID)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, lp)
}

func (h *Handler) setLostStatus(w http.ResponseWriter, r *http.Request) {
	uid := httpserver.UserIDFromRequest(r)
	petID, err := httpserver.PathID(r, "pet_id")
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	var req struct {
		IsLost int `json:"is_lost" validate:"oneof=0 1"`
	}
	if err := httpserver.DecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	status := StatusLost
	if req.IsLost == 0 {
		status = StatusReturned
	}
	if err := h.svc.SetStatus(r.Context(), uid, petID, status); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

func (h *Handler) delete(w http.ResponseWriter, r *http.Request) {
	uid := httpserver.UserIDFromRequest(r)
	petID, err := httpserver.PathID(r, "pet_id")
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	if err := h.svc.Delete(r.Context(), uid, petID); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

func (h *Handler) listByUser(w http.ResponseWriter, r *http.Request) {
	uid := httpserver.UserIDFromRequest(r)
	list, err := h.svc.ListByUser(r.Context(), uid)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]interface{}{"list": list})
}

func (h *Handler) listNearby(w http.ResponseWriter, r *http.Request) {
	q := r.URL.Query()
	lo, _ := strconv.ParseFloat(q.Get("lo"), 64)
	la, _ := strconv.ParseFloat(q.Get("la"), 64)
	radius, _ := strconv.ParseFloat(q.Get("radius"), 64)
	if lo == 0 || la == 0 {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	list, err := h.svc.ListNearby(r.Context(), NearbyParams{Lo: lo, La: la, Radius: radius})
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]interface{}{"list": list})
}

// collect implements POST /v1/lost_collection.
// 修复问题1: body userid must match the authenticated userID.
func (h *Handler) collect(w http.ResponseWriter, r *http.Request) {
	uid := httpserver.UserIDFromRequest(r)
	var req struct {
		UserID int64 `json:"userid" validate:"required"`
		PetID  int64 `json:"pet_id" validate:"required"`
	}
	if err := httpserver.DecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	// 修复问题1: 仅本人可收藏（body userid == ctx.userID）。
	if req.UserID != uid {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrForbidden)
		return
	}
	if err := h.svc.Collect(r.Context(), uid, req.PetID); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

// uncollect implements DELETE /v1/lost_collection/{userid}/{pet_id}.
// 修复问题1: path userid must match the authenticated userID.
func (h *Handler) uncollect(w http.ResponseWriter, r *http.Request) {
	uid := httpserver.UserIDFromRequest(r)
	pathUID, err := httpserver.PathID(r, "userid")
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	petID, err := httpserver.PathID(r, "pet_id")
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	if pathUID != uid {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrForbidden)
		return
	}
	if err := h.svc.Uncollect(r.Context(), uid, petID); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

// listCollections implements GET /v1/lost_collection/{userid}.
// 修复问题1: path userid must match the authenticated userID.
func (h *Handler) listCollections(w http.ResponseWriter, r *http.Request) {
	uid := httpserver.UserIDFromRequest(r)
	pathUID, err := httpserver.PathID(r, "userid")
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	if pathUID != uid {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrForbidden)
		return
	}
	q := r.URL.Query()
	lo, _ := strconv.ParseFloat(q.Get("lo"), 64)
	la, _ := strconv.ParseFloat(q.Get("la"), 64)
	page := httpserver.QueryPage(r)
	list, err := h.svc.ListCollections(r.Context(), uid, lo, la, page.Size, page.Offset())
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]interface{}{"list": list})
}
