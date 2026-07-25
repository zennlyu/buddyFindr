package notify

import (
	"context"
	"encoding/json"
	"log/slog"
	"net/http"
	"strconv"
	"time"

	"github.com/go-chi/chi/v5"
	"nhooyr.io/websocket"
)

// service implements Service.
type service struct {
	repo Repository
	fcm  FCMClient
	hub  Hub
}

// NewService constructs a notify Service.
func NewService(repo Repository, fcm FCMClient, hub Hub) Service {
	return &service{repo: repo, fcm: fcm, hub: hub}
}

func (s *service) PushToDevice(ctx context.Context, userID string, event DeviceEvent) error {
	data, err := json.Marshal(map[string]interface{}{
		"cmd":  "push_msg",
		"data": event,
	})
	if err != nil {
		return err
	}
	s.hub.SendToUser(ctx, userID, data)
	return nil
}

func (s *service) SendOfficial(ctx context.Context, fcmToken, pid string, userID int64, msg PushMessage) error {
	// Persist first, then attempt FCM delivery.
	if err := s.repo.SavePushMessage(ctx, pid, userID, msg, time.Now().UnixMilli()); err != nil {
		return err
	}
	if s.fcm != nil {
		_ = s.fcm.Send(ctx, fcmToken, msg)
	}
	return nil
}

func (s *service) ListPushMessages(ctx context.Context, pid string, page, size int) ([]*PushMessage, error) {
	return s.repo.ListPushMessages(ctx, pid, page, size)
}

func (s *service) Handshake(ctx context.Context, userID string, conn Conn) error {
	if !s.hub.Register(userID, conn) {
		return ErrUnauthorized
	}
	return nil
}

func (s *service) Disconnect(userID string, conn Conn) {
	s.hub.Unregister(userID, conn)
}

// Handler wires the notify WebSocket endpoint and the push_msg list HTTP route.
type Handler struct {
	svc    Service
	logger *slog.Logger
}

// NewHandler constructs the notify handler.
func NewHandler(svc Service, logger *slog.Logger) *Handler {
	return &Handler{svc: svc, logger: logger}
}

// Mount registers notify routes on an authenticated sub-router.
func (h *Handler) Mount(r chi.Router) {
	r.Get("/v1/notify/ws", h.serveWS)
	r.Get("/v1/push_msg/{pid}", h.listPushMessages)
}

// serveWS upgrades the device-notify connection.
// 修复问题5: token via header (validated by AuthMiddleware before this runs),
// NOT via URL query param.
func (h *Handler) serveWS(w http.ResponseWriter, r *http.Request) {
	userID := userIDFromCtx(r)
	if userID == "" {
		http.Error(w, "unauthorized", http.StatusUnauthorized)
		return
	}
	c, err := websocket.Accept(w, r, &websocket.AcceptOptions{
		InsecureSkipVerify: false,
	})
	if err != nil {
		h.logger.Warn("notify ws accept failed", slog.Any("err", err))
		return
	}
	defer c.Close(websocket.StatusNormalClosure, "closing")

	conn := &wsConn{c: c}
	if err := h.svc.Handshake(r.Context(), userID, conn); err != nil {
		h.logger.Warn("notify handshake failed", slog.String("user_id", userID), slog.Any("err", err))
		return
	}
	defer h.svc.Disconnect(userID, conn)

	// Keep the connection open; the server pushes device events as they occur.
	for {
		if _, _, err := c.Read(r.Context()); err != nil {
			return
		}
	}
}

func (h *Handler) listPushMessages(w http.ResponseWriter, r *http.Request) {
	pid := chi.URLParam(r, "pid")
	page, _ := strconv.Atoi(r.URL.Query().Get("page"))
	size, _ := strconv.Atoi(r.URL.Query().Get("size"))
	if page <= 0 {
		page = 1
	}
	if size <= 0 {
		size = 10
	}
	list, err := h.svc.ListPushMessages(r.Context(), pid, page, size)
	if err != nil {
		http.Error(w, "internal error", http.StatusInternalServerError)
		return
	}
	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(map[string]interface{}{"list": list})
}

// userIDFromCtx is injected by the wiring layer (see chat.SetUserIDFunc).
var userIDFromCtx = func(r *http.Request) string { return "" }

// SetUserIDFunc lets the wiring layer inject the real ctx→userID reader.
func SetUserIDFunc(f func(r *http.Request) string) {
	userIDFromCtx = f
}

// wsConn adapts nhooyr.io/websocket.Conn to the notify Conn interface.
type wsConn struct {
	c *websocket.Conn
}

func (w *wsConn) Send(ctx context.Context, data []byte) error {
	return w.c.Write(ctx, websocket.MessageText, data)
}

func (w *wsConn) Close(code int, reason string) error {
	return w.c.Close(websocket.StatusNormalClosure, reason)
}
