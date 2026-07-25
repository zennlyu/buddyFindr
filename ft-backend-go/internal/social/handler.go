package social

import (
	"net/http"
	"strconv"

	"github.com/go-chi/chi/v5"
	"github.com/go-playground/validator/v10"
	"log/slog"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// Handler wires social HTTP endpoints. Routes require auth.
type Handler struct {
	svc    Service
	v      *validator.Validate
	logger *slog.Logger
}

// NewHandler constructs the social handler.
func NewHandler(svc Service, logger *slog.Logger) *Handler {
	return &Handler{svc: svc, v: validator.New(), logger: logger}
}

// Mount registers social routes on an authenticated sub-router.
func (h *Handler) Mount(r chi.Router) {
	r.Post("/v1/following", h.follow)
	r.Delete("/v1/following/{pet_id}/{friend_pet_id}", h.unfollow)
	r.Get("/v1/following/{pet_id}", h.listFollowing)
	r.Get("/v1/follower/{pet_id}", h.listFollowers)
	r.Post("/v1/blocked", h.block)
	r.Get("/v1/blocked/{pet_id}", h.listBlocked)
}

func (h *Handler) follow(w http.ResponseWriter, r *http.Request) {
	var req struct {
		PetID       int64 `json:"pet_id" validate:"required"`
		FriendPetID int64 `json:"friend_pet_id" validate:"required"`
	}
	if err := decodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	if err := h.svc.Follow(r.Context(), req.PetID, req.FriendPetID); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

func (h *Handler) unfollow(w http.ResponseWriter, r *http.Request) {
	petID, err := parseID(chi.URLParam(r, "pet_id"))
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	friendPetID, err := parseID(chi.URLParam(r, "friend_pet_id"))
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	if err := h.svc.Unfollow(r.Context(), petID, friendPetID); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

func (h *Handler) listFollowing(w http.ResponseWriter, r *http.Request) {
	petID, err := parseID(chi.URLParam(r, "pet_id"))
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	list, err := h.svc.ListFollowing(r.Context(), petID)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]interface{}{"list": list})
}

func (h *Handler) listFollowers(w http.ResponseWriter, r *http.Request) {
	petID, err := parseID(chi.URLParam(r, "pet_id"))
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	list, err := h.svc.ListFollowers(r.Context(), petID)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]interface{}{"list": list})
}

func (h *Handler) block(w http.ResponseWriter, r *http.Request) {
	var req struct {
		PetID       int64 `json:"pet_id" validate:"required"`
		FriendPetID int64 `json:"friend_pet_id" validate:"required"`
	}
	if err := decodeJSON(r, h.v, &req); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	if err := h.svc.Block(r.Context(), req.PetID, req.FriendPetID); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}

func (h *Handler) listBlocked(w http.ResponseWriter, r *http.Request) {
	petID, err := parseID(chi.URLParam(r, "pet_id"))
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	list, err := h.svc.ListBlocked(r.Context(), petID)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]interface{}{"list": list})
}

func parseID(s string) (int64, error) {
	return strconv.ParseInt(s, 10, 64)
}
