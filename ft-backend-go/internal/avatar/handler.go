// Package avatar implements the stateless GET /v1/avatars endpoint that
// returns the catalog of system-provided avatars grouped by category.
package avatar

import (
	"context"
	"net/http"

	"github.com/go-chi/chi/v5"
	"log/slog"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// Avatar is a system-provided avatar row.
type Avatar struct {
	ID       int64  `json:"id"`
	Category string `json:"category"`
	Path     string `json:"path"`
}

// AvatarGroup groups avatar paths by category for the response payload.
type AvatarGroup struct {
	Category string   `json:"categ"`
	Paths    []string `json:"avts"`
}

// Repository is the storage interface for avatars.
type Repository interface {
	List(ctx context.Context) ([]Avatar, error)
}

// Handler wires the avatar HTTP endpoint.
type Handler struct {
	repo   Repository
	logger *slog.Logger
}

// NewHandler constructs the avatar handler.
func NewHandler(repo Repository, logger *slog.Logger) *Handler {
	return &Handler{repo: repo, logger: logger}
}

// Mount implements httpserver.RouteMounter.
func (h *Handler) Mount(r chi.Router) {
	r.Get("/v1/avatars", h.list)
}

// list returns the avatar catalog grouped by category.
func (h *Handler) list(w http.ResponseWriter, r *http.Request) {
	rows, err := h.repo.List(r.Context())
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	// Group paths by category, preserving first-seen order.
	order := make([]string, 0, 8)
	groups := make(map[string]*AvatarGroup)
	for _, a := range rows {
		g, ok := groups[a.Category]
		if !ok {
			g = &AvatarGroup{Category: a.Category, Paths: []string{}}
			groups[a.Category] = g
			order = append(order, a.Category)
		}
		g.Paths = append(g.Paths, a.Path)
	}
	list := make([]*AvatarGroup, 0, len(order))
	for _, cat := range order {
		list = append(list, groups[cat])
	}
	httpserver.RespondOK(w, map[string]interface{}{"list": list})
}
