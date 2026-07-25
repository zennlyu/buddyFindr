// Package zone implements the stateless GET /v1/zones endpoint that returns
// the list of supported phone login regions.
package zone

import (
	"context"
	"net/http"

	"github.com/go-chi/chi/v5"
	"log/slog"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// Zone is a supported phone-login region row.
type Zone struct {
	ID   int64  `json:"id"`
	Zone string `json:"zone"`
	En   string `json:"en"`
	Zh   string `json:"zh"`
}

// Repository is the storage interface for zones.
type Repository interface {
	List(ctx context.Context) ([]Zone, error)
}

// Handler wires the zone HTTP endpoint.
type Handler struct {
	repo   Repository
	logger *slog.Logger
}

// NewHandler constructs the zone handler.
func NewHandler(repo Repository, logger *slog.Logger) *Handler {
	return &Handler{repo: repo, logger: logger}
}

// Mount implements httpserver.RouteMounter.
func (h *Handler) Mount(r chi.Router) {
	r.Get("/v1/zones", h.list)
}

func (h *Handler) list(w http.ResponseWriter, r *http.Request) {
	zones, err := h.repo.List(r.Context())
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]interface{}{"list": zones})
}
