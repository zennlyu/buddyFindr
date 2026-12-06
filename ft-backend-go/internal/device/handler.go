package device

import (
	"errors"
	"net/http"
	"strconv"

	"github.com/go-chi/chi/v5"
	"github.com/go-playground/validator/v10"
	"log/slog"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// Handler wires device HTTP endpoints. Routes require auth.
type Handler struct {
	svc    Service
	v      *validator.Validate
	logger *slog.Logger
}

// NewHandler constructs the device handler.
func NewHandler(svc Service, logger *slog.Logger) *Handler {
	return &Handler{svc: svc, v: validator.New(), logger: logger}
}

// Mount registers device routes on an authenticated sub-router.
func (h *Handler) Mount(r chi.Router) {
	r.Post("/v1/collar", h.bind)
	r.Put("/v1/collar/{cid}/mode", h.setMode)
	r.Put("/v1/collar/{cid}/visible", h.setVisible)
	r.Put("/v1/collar/{cid}/snapshot", h.snapshot)
	r.Put("/v1/collar/{cid}/buzz", h.buzz)
	r.Put("/v1/collar/{cid}/hotspot", h.hotspot)
	r.Put("/v1/collar/{cid}/battery", h.battery)
	r.Put("/v1/collar/{cid}/reset", h.reset)
	r.Delete("/v1/collar/{cid}", h.unbind)
	r.Get("/v1/collars/{userid}", h.listByUser)
	r.Get("/v1/collar/{cid}", h.get)
	// L5 additions: GPS / track / pics / neighbours.
	r.Get("/v1/gps/{pet_id}", h.getPetGps)
	r.Get("/v1/track/{pet_id}", h.getTrack)
	r.Get("/v1/pic/{pic_id}", h.getPic)
	r.Get("/v1/pics/{userid}", h.listPics)
	r.Get("/v1/neighbours", h.listNeighbours)
}

func (h *Handler) bind(w http.ResponseWriter, r *http.Request) {
	var req BindParams
	if err := httpserver.DecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	c, err := h.svc.Bind(r.Context(), req)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, c)
}

func (h *Handler) setMode(w http.ResponseWriter, r *http.Request) {
	uid := httpserver.UserIDFromRequest(r)
	cid := chi.URLParam(r, "cid")
	var req struct {
		Mode int `json:"mode" validate:"oneof=0 1 2"`
	}
	if err := httpserver.DecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	if err := h.svc.SetMode(r.Context(), uid, cid, req.Mode); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

func (h *Handler) setVisible(w http.ResponseWriter, r *http.Request) {
	uid := httpserver.UserIDFromRequest(r)
	cid := chi.URLParam(r, "cid")
	var req struct {
		Visible int `json:"visible" validate:"oneof=0 1"`
	}
	if err := httpserver.DecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	if err := h.svc.SetVisible(r.Context(), uid, cid, req.Visible); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

func (h *Handler) snapshot(w http.ResponseWriter, r *http.Request) {
	uid := httpserver.UserIDFromRequest(r)
	cid := chi.URLParam(r, "cid")
	var req struct {
		Type  int `json:"type" validate:"oneof=0 1 2"`
		Flash int `json:"flash" validate:"oneof=0 1 2"`
	}
	if err := httpserver.DecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	picID, err := h.svc.Snapshot(r.Context(), uid, cid, req.Type, req.Flash)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, map[string]string{"pic_id": picID})
}

func (h *Handler) buzz(w http.ResponseWriter, r *http.Request) {
	uid := httpserver.UserIDFromRequest(r)
	cid := chi.URLParam(r, "cid")
	var req struct {
		Open int `json:"open" validate:"oneof=0 1"`
	}
	if err := httpserver.DecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	if err := h.svc.Buzz(r.Context(), uid, cid, req.Open); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

func (h *Handler) hotspot(w http.ResponseWriter, r *http.Request) {
	uid := httpserver.UserIDFromRequest(r)
	cid := chi.URLParam(r, "cid")
	var req struct {
		Type     int       `json:"type" validate:"oneof=1 2 3"`
		Hotspots []Hotspot `json:"hotspots" validate:"required,dive"`
	}
	if err := httpserver.DecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	if err := h.svc.Hotspot(r.Context(), uid, cid, req.Type, req.Hotspots); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

func (h *Handler) battery(w http.ResponseWriter, r *http.Request) {
	cid := chi.URLParam(r, "cid")
	var req struct {
		Battery int `json:"battery" validate:"min=0,max=100"`
	}
	if err := httpserver.DecodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	if err := h.svc.UpdateBattery(r.Context(), cid, req.Battery); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

func (h *Handler) reset(w http.ResponseWriter, r *http.Request) {
	uid := httpserver.UserIDFromRequest(r)
	cid := chi.URLParam(r, "cid")
	if err := h.svc.Reset(r.Context(), uid, cid); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

func (h *Handler) unbind(w http.ResponseWriter, r *http.Request) {
	uid := httpserver.UserIDFromRequest(r)
	cid := chi.URLParam(r, "cid")
	vcode := r.URL.Query().Get("vcode")
	if err := h.svc.Unbind(r.Context(), uid, cid, vcode); err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

func (h *Handler) listByUser(w http.ResponseWriter, r *http.Request) {
	// 修复问题1: path userid must equal the authenticated userID.
	pathUID, err := httpserver.PathID(r, "userid")
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	uid := httpserver.UserIDFromRequest(r)
	if uid != pathUID {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrForbidden)
		return
	}
	list, err := h.svc.ListByUser(r.Context(), uid)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, map[string]interface{}{"list": list})
}

func (h *Handler) get(w http.ResponseWriter, r *http.Request) {
	cid := chi.URLParam(r, "cid")
	c, err := h.svc.Get(r.Context(), cid)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, c)
}

// ----------------------------------------------------------------------------
// L5: GPS / track / pics / neighbours handlers
// ----------------------------------------------------------------------------

func (h *Handler) getPetGps(w http.ResponseWriter, r *http.Request) {
	petID, err := httpserver.PathID(r, "pet_id")
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	gps, err := h.svc.GetPetGps(r.Context(), petID)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, gps)
}

func (h *Handler) getTrack(w http.ResponseWriter, r *http.Request) {
	petID, err := httpserver.PathID(r, "pet_id")
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	duration := 24
	if d := r.URL.Query().Get("duration"); d != "" {
		if v, err := strconv.Atoi(d); err == nil {
			duration = v
		}
	}
	points, err := h.svc.GetTrack(r.Context(), petID, duration)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, map[string]interface{}{"list": points})
}

func (h *Handler) getPic(w http.ResponseWriter, r *http.Request) {
	picID := chi.URLParam(r, "pic_id")
	pic, err := h.svc.GetPic(r.Context(), picID)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, pic)
}

func (h *Handler) listPics(w http.ResponseWriter, r *http.Request) {
	// 修复问题1: path userid must equal the authenticated userID.
	pathUID, err := httpserver.PathID(r, "userid")
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	uid := httpserver.UserIDFromRequest(r)
	if uid != pathUID {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrForbidden)
		return
	}
	pageNum := 1
	pageSize := 10
	if v := r.URL.Query().Get("page_num"); v != "" {
		if n, err := strconv.Atoi(v); err == nil && n > 0 {
			pageNum = n
		}
	}
	if v := r.URL.Query().Get("page_size"); v != "" {
		if n, err := strconv.Atoi(v); err == nil && n > 0 {
			pageSize = n
		}
	}
	q := PicQuery{
		UserID:   uid,
		CID:      r.URL.Query().Get("cid"),
		PageNum:  pageNum,
		PageSize: pageSize,
	}
	pics, err := h.svc.ListPics(r.Context(), q)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, map[string]interface{}{"list": pics})
}

func (h *Handler) listNeighbours(w http.ResponseWriter, r *http.Request) {
	family, err := strconv.Atoi(r.URL.Query().Get("family"))
	if err != nil || (family != 0 && family != 1) {
		httpserver.RespondError(w, r, h.logger, httpserver.NewAppError(http.StatusBadRequest, "BAD_REQUEST", "family is required (0 or 1)", nil))
		return
	}
	lo, err := strconv.ParseFloat(r.URL.Query().Get("lo"), 64)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.NewAppError(http.StatusBadRequest, "BAD_REQUEST", "lo (longitude) is required", nil))
		return
	}
	la, err := strconv.ParseFloat(r.URL.Query().Get("la"), 64)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.NewAppError(http.StatusBadRequest, "BAD_REQUEST", "la (latitude) is required", nil))
		return
	}
	q := NeighbourQuery{Family: family, Lo: lo, La: la}
	if v := r.URL.Query().Get("radius"); v != "" {
		if f, err := strconv.ParseFloat(v, 64); err == nil {
			q.Radius = f
		}
	}
	q.Breed = r.URL.Query().Get("breed")
	if v := r.URL.Query().Get("gender"); v != "" {
		if n, err := strconv.Atoi(v); err == nil {
			q.Gender = n
		}
	}
	if v := r.URL.Query().Get("min_age"); v != "" {
		if f, err := strconv.ParseFloat(v, 64); err == nil {
			q.MinAge = f
		}
	}
	if v := r.URL.Query().Get("max_age"); v != "" {
		if f, err := strconv.ParseFloat(v, 64); err == nil {
			q.MaxAge = f
		}
	}
	list, err := h.svc.ListNeighbours(r.Context(), q)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, mapErr(err))
		return
	}
	httpserver.RespondOK(w, map[string]interface{}{"list": list})
}

// mapErr translates domain errors (ErrForbidden, ErrNotFound,
// ErrInvalidVCode) into the canonical httpserver.AppError equivalents so
// RespondError emits the correct HTTP status (403 / 404 / 401) instead of
// a default 500.
func mapErr(err error) error {
	if errors.Is(err, ErrForbidden) {
		return httpserver.ErrForbidden
	}
	if errors.Is(err, ErrNotFound) {
		return httpserver.ErrNotFound
	}
	if errors.Is(err, ErrInvalidVCode) {
		return httpserver.ErrUnauthorized
	}
	return err
}
