// Package breed implements the stateless GET /v1/breeds endpoint that returns
// the catalog of pet breeds grouped by family (cat/dog) and selected by lang.
package breed

import (
	"context"
	"net/http"

	"github.com/go-chi/chi/v5"
	"log/slog"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// Breed is a catalog row for a pet breed.
type Breed struct {
	ID      int64  `json:"id"`
	Family  int    `json:"family"` // 0: cat; 1: dog
	BreedZh string `json:"breed_zh"`
	BreedEn string `json:"breed_en"`
}

// BreedItem is one breed entry in the response, with the name selected by lang.
type BreedItem struct {
	ID    int64  `json:"id"`
	Breed string `json:"breed"`
}

// Breeds is the grouped response payload: cats and dogs separated by family.
type Breeds struct {
	Cat []BreedItem `json:"cat"`
	Dog []BreedItem `json:"dog"`
}

// Repository is the storage interface for breeds.
type Repository interface {
	List(ctx context.Context) ([]Breed, error)
}

// Handler wires the breed HTTP endpoint.
type Handler struct {
	repo   Repository
	logger *slog.Logger
}

// NewHandler constructs the breed handler.
func NewHandler(repo Repository, logger *slog.Logger) *Handler {
	return &Handler{repo: repo, logger: logger}
}

// Mount implements httpserver.RouteMounter.
func (h *Handler) Mount(r chi.Router) {
	r.Get("/v1/breeds", h.list)
}

// list returns the breed catalog grouped by family, with names selected by
// the lang query param (EN/ZH; defaults to EN).
func (h *Handler) list(w http.ResponseWriter, r *http.Request) {
	rows, err := h.repo.List(r.Context())
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	lang := r.URL.Query().Get("lang")
	useZH := lang == "ZH" || lang == "zh"

	out := Breeds{Cat: []BreedItem{}, Dog: []BreedItem{}}
	for _, b := range rows {
		name := b.BreedEn
		if useZH && b.BreedZh != "" {
			name = b.BreedZh
		}
		item := BreedItem{ID: b.ID, Breed: name}
		if b.Family == 0 {
			out.Cat = append(out.Cat, item)
		} else {
			out.Dog = append(out.Dog, item)
		}
	}
	httpserver.RespondOK(w, out)
}
