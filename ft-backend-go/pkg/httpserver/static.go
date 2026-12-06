package httpserver

import (
	"net/http"
	"path"
	"strings"
)

// StaticFiles serves files from dir without directory listings. Uploaded
// files are still public-by-URL by design (see TASK_POOL SEC-03); this handler
// only removes enumeration and MIME sniffing.
func StaticFiles(dir string) http.Handler {
	files := http.FileServer(http.Dir(dir))
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		cleaned := path.Clean("/" + r.URL.Path)
		if cleaned == "/" || strings.HasSuffix(r.URL.Path, "/") {
			http.NotFound(w, r)
			return
		}
		w.Header().Set("X-Content-Type-Options", "nosniff")
		files.ServeHTTP(w, r)
	})
}
