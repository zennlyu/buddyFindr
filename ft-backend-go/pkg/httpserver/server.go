package httpserver

import (
	"context"
	"errors"
	"log/slog"
	"net/http"
	"time"

	"github.com/go-chi/chi/v5"
	chimw "github.com/go-chi/chi/v5/middleware"
)

// Config holds HTTP server configuration.
type Config struct {
	Addr               string
	CORSAllowedOrigins string
}

// Deps bundles the collaborators the router needs. The auth verifier is
// optional so that routes can be mounted even before auth is wired up.
type Deps struct {
	Logger       *slog.Logger
	AuthVerifier TokenVerifier
	SignSecret   string
	CORSAllowed  []string
	// RateLimiter may be nil if Redis is unavailable; middleware fails open.
	RateLimiter RateLimiter
}

// NewRouter builds the top-level chi router with the full middleware chain
// and mounts /healthz. Domain routes are mounted by cmd/api via the
// RouteMounter interface (kept out of pkg to avoid import cycles).
type RouteMounter interface {
	Mount(r chi.Router)
}

// NewServer constructs the *http.Server. mounters register domain routes
// under /v1 inside an authenticated group where applicable.
func NewServer(cfg Config, deps Deps, mounters []RouteMounter) *http.Server {
	r := chi.NewRouter()

	// Global middleware chain (order matters).
	r.Use(chimw.RealIP)
	r.Use(RequestIDMiddleware())
	r.Use(RecoverMiddleware(deps.Logger))
	r.Use(LoggerMiddleware(deps.Logger))
	r.Use(corsMiddleware(deps.CORSAllowed))

	// Health check (unauthenticated).
	r.Get("/healthz", func(w http.ResponseWriter, r *http.Request) {
		RespondOK(w, map[string]string{"status": "ok"})
	})

	// /v1 group: signature verification applies to all write methods.
	r.Route("/v1", func(r chi.Router) {
		r.Use(SignMiddleware(deps.SignSecret, deps.Logger))

		// Public (no-auth) routes are mounted by mounters themselves.
		// Authenticated sub-routers must apply AuthMiddleware explicitly
		// so that public endpoints (login/register/vcode) stay open.
		for _, m := range mounters {
			m.Mount(r)
		}
	})

	return &http.Server{
		Addr:              cfg.Addr,
		Handler:           r,
		ReadHeaderTimeout: 10 * time.Second,
		ReadTimeout:       30 * time.Second,
		WriteTimeout:      30 * time.Second,
		IdleTimeout:       120 * time.Second,
	}
}

// Run starts the HTTP server and blocks until ctx is cancelled, then
// performs a graceful shutdown with a timeout.
func Run(srv *http.Server, logger *slog.Logger, ctx context.Context) error {
	errCh := make(chan error, 1)
	go func() {
		logger.Info("http server starting", slog.String("addr", srv.Addr))
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			errCh <- err
		}
		close(errCh)
	}()

	select {
	case err := <-errCh:
		return err
	case <-ctx.Done():
		logger.Info("shutdown signal received, draining...")
		shutdownCtx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
		defer cancel()
		if err := srv.Shutdown(shutdownCtx); err != nil {
			logger.Error("graceful shutdown failed", slog.Any("err", err))
			return err
		}
		logger.Info("http server stopped")
		return nil
	}
}

// corsMiddleware is a minimal allowed-origins CORS handler.
// 修复问题5: 旧代码 setAllowedOrigins("*") 完全开放；此处收紧为配置列表。
func corsMiddleware(allowed []string) func(http.Handler) http.Handler {
	allow := make(map[string]struct{}, len(allowed))
	for _, o := range allowed {
		allow[o] = struct{}{}
	}
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			origin := r.Header.Get("Origin")
			if _, ok := allow[origin]; ok {
				w.Header().Set("Access-Control-Allow-Origin", origin)
				w.Header().Set("Vary", "Origin")
				w.Header().Set("Access-Control-Allow-Methods", "GET,POST,PUT,DELETE,PATCH,OPTIONS")
				w.Header().Set("Access-Control-Allow-Headers", "Authorization,Content-Type,FC-Sign,X-Request-ID")
				w.Header().Set("Access-Control-Allow-Credentials", "true")
			}
			if r.Method == http.MethodOptions {
				w.WriteHeader(http.StatusNoContent)
				return
			}
			next.ServeHTTP(w, r)
		})
	}
}
