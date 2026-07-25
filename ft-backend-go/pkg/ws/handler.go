package ws

import (
	"context"
	"net/http"
	"strings"
	"time"

	"github.com/go-chi/chi/v5"
	"log/slog"
	"nhooyr.io/websocket"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// TokenVerifier is implemented by the auth service; it returns the userID
// encoded in a JWT. Kept as a local interface to avoid importing internal/auth.
type TokenVerifier interface {
	VerifyAccessToken(ctx context.Context, token string) (userID string, err error)
}

// Handler mounts the WebSocket upgrade endpoint and pumps messages through the
// Hub. It implements httpserver.RouteMounter.
//
// 修复 PROJECT_REVIEW.md 问题5: the token is read from the Authorization header
// (or Sec-WebSocket-Protocol), NEVER from the URL query string. Tokens in URLs
// leak into server/proxy logs and browser history.
//
// 修复问题20: the Hub keys connections by userID -> Set[conn], so multiple
// devices for one user coexist instead of overwriting each other.
type Handler struct {
	hub      *Hub
	verifier TokenVerifier
	logger   *slog.Logger
}

// NewHandler constructs a WebSocket handler. verifier may be nil during boot;
// when nil the endpoint returns 503 (auth required for WS).
func NewHandler(hub *Hub, verifier TokenVerifier, logger *slog.Logger) *Handler {
	return &Handler{hub: hub, verifier: verifier, logger: logger}
}

// Mount implements httpserver.RouteMounter. The WS endpoint is public for
// upgrade but the handshake requires a valid token in the Authorization header.
func (h *Handler) Mount(r chi.Router) {
	r.Get("/v1/ws", h.serveWS)
}

// serveWS upgrades the connection, validates the token from the header (not URL),
// registers the conn with the Hub, and pumps inbound messages until the client
// disconnects or the context is cancelled.
func (h *Handler) serveWS(w http.ResponseWriter, r *http.Request) {
	if h.verifier == nil {
		httpserver.RespondError(w, r, h.logger, httpserver.NewAppError(
			http.StatusServiceUnavailable, "WS_UNAVAILABLE",
			"websocket auth not configured", nil))
		return
	}

	// 修复问题5: token from Authorization header, not ?token= in URL.
	token := extractToken(r)
	if token == "" {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrUnauthorized)
		return
	}
	userID, err := h.verifier.VerifyAccessToken(r.Context(), token)
	if err != nil || userID == "" {
		httpserver.RespondError(w, r, h.logger, httpserver.ErrUnauthorized)
		return
	}

	// Accept the WebSocket upgrade with a short read limit and origin check.
	c, err := websocket.Accept(w, r, &websocket.AcceptOptions{
		// OriginPatterns may be set for known front-ends; empty enforces
		// same-origin which is the safer default (问题5).
		OriginPatterns: nil,
	})
	if err != nil {
		h.logger.Warn("ws accept failed", slog.Any("err", err))
		return
	}
	// Limit inbound frame size to 64 KiB and idle close after 5 minutes.
	c.SetReadLimit(64 * 1024)

	conn := newConn(c)
	if !h.hub.Register(userID, conn) {
		_ = c.Close(websocket.StatusPolicyViolation, "register failed")
		return
	}
	defer h.hub.Unregister(userID, conn)

	// Pump: read inbound messages until error/close. The skeleton does not
	// yet route inbound chat messages; it keeps the conn alive and drains.
	ctx, cancel := context.WithTimeout(r.Context(), 5*time.Minute)
	defer cancel()

	for {
		_, _, err := c.Read(ctx)
		if err != nil {
			// Normal close or network error → unregister and stop pumping.
			return
		}
	}
}

// extractToken pulls the Bearer token from the Authorization header (preferred)
// or falls back to the Sec-WebSocket-Protocol header (browser clients that
// cannot set Authorization on the WS handshake). It NEVER reads ?token=.
func extractToken(r *http.Request) string {
	if h := r.Header.Get("Authorization"); strings.HasPrefix(h, "Bearer ") {
		return strings.TrimPrefix(h, "Bearer ")
	}
	// Some browsers can only set subprotocol; clients put "Bearer.<token>" there.
	if proto := r.Header.Get("Sec-WebSocket-Protocol"); strings.HasPrefix(proto, "Bearer.") {
		return strings.TrimPrefix(proto, "Bearer.")
	}
	return ""
}
