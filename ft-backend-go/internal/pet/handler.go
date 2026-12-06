package pet

import (
	"errors"
	"net/http"
	"strconv"

	"github.com/go-chi/chi/v5"
	"github.com/go-playground/validator/v10"
	"log/slog"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// ErrForbidden is returned when an operation is not permitted for the caller.
var ErrForbidden = httpserver.ErrForbidden

// Handler wires pet HTTP endpoints. Routes require auth.
type Handler struct {
	svc    Service
	v      *validator.Validate
	logger *slog.Logger
}

// NewHandler constructs the pet handler.
func NewHandler(svc Service, logger *slog.Logger) *Handler {
	return &Handler{svc: svc, v: validator.New(), logger: logger}
}

// Mount registers pet routes on an authenticated sub-router.
func (h *Handler) Mount(r chi.Router) {
	r.Post("/v1/pet", h.create)
	r.Get("/v1/pet/{pet_id}", h.get)
	r.Put("/v1/pet/{pet_id}", h.update)
	r.Put("/v1/pets/{pet_id}/status", h.updateStatus)
	r.Get("/v1/pets/{userid}", h.listByUser)
	r.Delete("/v1/pets/{pet_id}", h.delete)
}

func (h *Handler) create(w http.ResponseWriter, r *http.Request) {
	uid := ctxUserID(r)
	var req CreatePetParams
	if err := petDecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	p, err := h.svc.Create(r.Context(), uid, req)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, map[string]string{"pet_id": strconv.FormatInt(p.ID, 10)})
}

func (h *Handler) get(w http.ResponseWriter, r *http.Request) {
	id, err := parseID(chi.URLParam(r, "pet_id"))
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	p, err := h.svc.Get(r.Context(), id)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, p)
}

func (h *Handler) update(w http.ResponseWriter, r *http.Request) {
	uid := ctxUserID(r)
	id, err := parseID(chi.URLParam(r, "pet_id"))
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	var req CreatePetParams
	if err := petDecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	if _, err := h.svc.Update(r.Context(), uid, id, req); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

func (h *Handler) updateStatus(w http.ResponseWriter, r *http.Request) {
	uid := ctxUserID(r)
	id, err := parseID(chi.URLParam(r, "pet_id"))
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	var req struct {
		Status string `json:"status" validate:"required"`
	}
	if err := petDecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	if err := h.svc.UpdateStatus(r.Context(), uid, id, req.Status); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

func (h *Handler) listByUser(w http.ResponseWriter, r *http.Request) {
	// 修复问题1/7: path userid must equal the authenticated userID.
	pathUID, err := parseID(chi.URLParam(r, "userid"))
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	uid := ctxUserID(r)
	if uid != pathUID {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrForbidden)
		return
	}
	pets, err := h.svc.ListByUser(r.Context(), uid)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, map[string]interface{}{"list": pets})
}

func (h *Handler) delete(w http.ResponseWriter, r *http.Request) {
	uid := ctxUserID(r)
	id, err := parseID(chi.URLParam(r, "pet_id"))
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	if err := h.svc.Delete(r.Context(), uid, id); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

// ctxUserID reads the authenticated userID from ctx (修复问题1).
func ctxUserID(r *http.Request) int64 {
	s := httpserver.UserIDFromContext(r.Context())
	id, _ := strconv.ParseInt(s, 10, 64)
	return id
}

// mapErr translates domain ErrNotFound → 404 so callers see the right status.
func mapErr(err error) error {
	if errors.Is(err, ErrNotFound) {
		return httpserver.ErrNotFound
	}
	return err
}

func parseID(s string) (int64, error) {
	return strconv.ParseInt(s, 10, 64)
}

// decodeJSON is shared request decoding + validation (defined in dto.go).
