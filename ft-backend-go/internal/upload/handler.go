package upload

import (
	"errors"
	"net/http"

	"github.com/go-chi/chi/v5"
	"log/slog"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// MaxUploadBytes caps one multipart request (file plus form overhead).
const MaxUploadBytes = 12 << 20

// Handler wires upload HTTP endpoints. Routes require auth.
type Handler struct {
	svc    Service
	logger *slog.Logger
}

// NewHandler constructs the upload handler.
func NewHandler(svc Service, logger *slog.Logger) *Handler {
	return &Handler{svc: svc, logger: logger}
}

// Mount registers upload routes on an authenticated sub-router.
func (h *Handler) Mount(r chi.Router) {
	r.Post("/v1/upload/avt/{uuid}", h.uploadAvatar)
	r.Delete("/v1/upload/avt/{uuid}", h.deleteAvatar)
	r.Post("/v1/upload/lostpet/{uuid}", h.uploadLostPet)
}

func (h *Handler) uploadAvatar(w http.ResponseWriter, r *http.Request) {
	h.upload(w, r, CategoryAvatar)
}

func (h *Handler) uploadLostPet(w http.ResponseWriter, r *http.Request) {
	h.upload(w, r, CategoryLostPet)
}

func (h *Handler) upload(w http.ResponseWriter, r *http.Request, cat Category) {
	uid := httpserver.UserIDFromRequest(r)
	uuidStr := chi.URLParam(r, "uuid")

	// Cap the whole request (headers + file) and keep 10 MB in memory.
	r.Body = http.MaxBytesReader(w, r.Body, MaxUploadBytes)
	if err := r.ParseMultipartForm(10 << 20); err != nil {
		var tooLarge *http.MaxBytesError
		if errors.As(err, &tooLarge) {
			httpserver.RespondError(w, r, h.logger, httpserver.ErrPayloadTooLarge)
			return
		}
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	f, fh, err := r.FormFile("file")
	if err != nil {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrBadRequest)
		return
	}
	defer f.Close()

	relPath, err := h.svc.Upload(r.Context(), uid, cat, uuidStr, fh)
	if err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]string{"path": relPath})
}

func (h *Handler) deleteAvatar(w http.ResponseWriter, r *http.Request) {
	uid := httpserver.UserIDFromRequest(r)
	uuidStr := chi.URLParam(r, "uuid")
	if err := h.svc.Delete(r.Context(), uid, CategoryAvatar, uuidStr); err != nil {
		httpserver.RespondError(w, r, h.logger, err)
		return
	}
	httpserver.RespondOK(w, map[string]bool{"ok": true})
}
