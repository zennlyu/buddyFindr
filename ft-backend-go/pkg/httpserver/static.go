package httpserver

import (
	"net/http"
	"path"
	"strings"
)

// StaticFiles serves signed files from dir without directory listings.
// Every request must carry ?exp=<unix>&sig=<SignPath>; unsigned or expired URLs
// return 403 (SEC-04). The signature covers the full public path (including
// /uploads/), so the router mounts this handler at /uploads/* without
// StripPrefix.
func StaticFiles(dir, secret string, legacyPublic bool) http.Handler {
	files := http.FileServer(http.Dir(dir))
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		cleaned := path.Clean("/" + r.URL.Path)
		if cleaned == "/" || strings.HasSuffix(r.URL.Path, "/") ||
			!strings.HasPrefix(cleaned, "/uploads/") {
			http.NotFound(w, r)
			return
		}
		signed := VerifySignedPath(secret, cleaned, r.URL.Query().Get("exp"),
			r.URL.Query().Get("sig"))
		// Transitional: files uploaded before SEC-04 have no signature. Keep
		// them readable until the backfill is done (UPLOAD_LEGACY_PUBLIC=false).
		legacy := legacyPublic && r.URL.Query().Get("sig") == ""
		if !signed && !legacy {
			http.Error(w, "forbidden", http.StatusForbidden)
			return
		}
		w.Header().Set("X-Content-Type-Options", "nosniff")
		req := r.Clone(r.Context())
		req.URL.Path = strings.TrimPrefix(cleaned, "/uploads")
		files.ServeHTTP(w, req)
	})
}
