// Package app is the composition root: it wires the HTTP boundary (middleware
// groups, health, static uploads) exactly once so that the production server
// and the integration-test harness cannot drift apart.
package app

import (
	"net/http"
	"time"

	"github.com/go-chi/chi/v5"
	"log/slog"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// Mounter is implemented by every domain handler.
type Mounter interface {
	Mount(r chi.Router)
}

// Deps is everything the router needs. Handlers are constructed by the caller
// (main or the test harness) so repositories can be swapped without changing
// the route topology.
type Deps struct {
	Logger             *slog.Logger
	SignSecret         string
	SignSecretPrevious string
	CORSOrigins        []string
	AuthVerifier       httpserver.TokenVerifier
	UploadDir          string
	UploadURLSecret    string
	UploadLegacyPublic bool

	// PublicWrites are mounted with FC-Sign (writes) but no auth: login,
	// register, vcode, sms.
	PublicWrites []Mounter
	// PublicReads are fully public GET-only reads: zones, breeds, avatars, sn.
	PublicReads []Mounter
	// Authenticated are mounted with FC-Sign + Bearer auth.
	Authenticated []Mounter
	// AuthenticatedUnsigned are mounted with Bearer auth only. Used by
	// multipart uploads: FC-Sign covers the raw body, which a browser/Dio
	// multipart encoder cannot reproduce byte-for-byte.
	AuthenticatedUnsigned []Mounter

	// HealthChecks are dependency probes for /readyz (postgres, redis).
	HealthChecks map[string]httpserver.CheckFunc

	// AuthRateLimit is the per-IP-and-path limit for public writes, per minute.
	// Zero disables the middleware.
	AuthRateLimit int
	RateLimiter   httpserver.RateLimiter
	TrustProxy    bool
}

// NewRouter builds the one canonical HTTP route topology.
func NewRouter(d Deps) chi.Router {
	r := chi.NewRouter()
	r.Use(httpserver.RequestIDMiddleware())
	r.Use(httpserver.RecoverMiddleware(d.Logger))
	r.Use(httpserver.LoggerMiddleware(d.Logger))
	r.Use(httpserver.CORSMiddleware(d.CORSOrigins))

	// Public writes — rate limit first, then signature verification (auth does
	// not apply).
	r.Group(func(r chi.Router) {
		if d.RateLimiter != nil && d.AuthRateLimit > 0 {
			r.Use(httpserver.RateLimitMiddleware(d.RateLimiter,
				func(req *http.Request) string {
					return "auth:" + httpserver.ClientIP(req, d.TrustProxy) + ":" + req.URL.Path
				}, d.AuthRateLimit, time.Minute, d.Logger))
		}
		r.Use(httpserver.SignMiddlewareWithPrevious(d.SignSecret, d.SignSecretPrevious, d.Logger))
		for _, m := range d.PublicWrites {
			m.Mount(r)
		}
	})

	// Public reads — no signature, no auth.
	for _, m := range d.PublicReads {
		m.Mount(r)
	}

	// Authenticated routes — signature + Bearer.
	r.Group(func(r chi.Router) {
		r.Use(httpserver.SignMiddlewareWithPrevious(d.SignSecret, d.SignSecretPrevious, d.Logger))
		r.Use(httpserver.AuthMiddleware(d.AuthVerifier, d.Logger))
		for _, m := range d.Authenticated {
			m.Mount(r)
		}
	})

	// Authenticated multipart routes — Bearer only (see Deps comment).
	r.Group(func(r chi.Router) {
		r.Use(httpserver.AuthMiddleware(d.AuthVerifier, d.Logger))
		for _, m := range d.AuthenticatedUnsigned {
			m.Mount(r)
		}
	})

	health := httpserver.Health{Checks: d.HealthChecks}
	r.Get("/healthz", health.Liveness)
	r.Get("/readyz", health.Readiness)

	// Uploaded files are served from UPLOAD_DIR at /uploads/* with exp+sig.
	r.Handle("/uploads/*", httpserver.StaticFiles(d.UploadDir, d.UploadURLSecret, d.UploadLegacyPublic))

	return r
}
