// Package sn implements the GET /v1/sn/{tag_id} endpoint — a scan-redirect
// that returns a 302 to the tag-info page, or 404 if the tag is unknown.
//
// 契约 (api/openapi.yaml GET /v1/sn/{tag_id}):
//
//	302 Location: <tag_info_base_url>/tag/info.html?tag_id=<tag_id>
//	404 NOT_FOUND when the tag is unknown.
//
// The legacy backend redirected to a fixed HTML page. There is no `tags`
// table in the schema, so this implementation validates the tag_id format
// and redirects to a configurable base URL. When a collar/tag mapping is
// added later, the handler can look it up before redirecting.
package sn

import (
	"fmt"
	"net/http"
	"strings"

	"github.com/go-chi/chi/v5"
	"log/slog"
)

// Handler wires the scan-redirect endpoint.
type Handler struct {
	baseURL string
	logger  *slog.Logger
}

// NewHandler constructs the sn handler. baseURL is the tag-info page origin
// (e.g. "https://followcat.me"); the redirect target is
// "<baseURL>/tag/info.html?tag_id=<tag_id>".
func NewHandler(baseURL string, logger *slog.Logger) *Handler {
	return &Handler{baseURL: baseURL, logger: logger}
}

// Mount implements httpserver.RouteMounter. /v1/sn/{tag_id} is public.
func (h *Handler) Mount(r chi.Router) {
	r.Get("/v1/sn/{tag_id}", h.resolve)
}

// resolve validates the tag_id and emits a 302 redirect to the tag-info page.
// tag_id is read via net/http's PathValue (chi forwards path params to it,
// so this works both in the live router and in httptest without a chi context).
func (h *Handler) resolve(w http.ResponseWriter, r *http.Request) {
	tagID := strings.TrimSpace(r.PathValue("tag_id"))
	if tagID == "" {
		// Fall back to chi's URLParam if PathValue is empty (older chi).
		tagID = strings.TrimSpace(chi.URLParam(r, "tag_id"))
	}
	if tagID == "" {
		http.NotFound(w, r)
		return
	}
	base := h.baseURL
	if base == "" {
		base = "https://followcat.me"
	}
	location := fmt.Sprintf("%s/tag/info.html?tag_id=%s", base, tagID)
	http.Redirect(w, r, location, http.StatusFound)
}
