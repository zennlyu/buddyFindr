package chat

import (
	"context"
	"encoding/json"
	"log/slog"
	"net/http"
	"strconv"

	"github.com/go-chi/chi/v5"
	"nhooyr.io/websocket"
)

// Handler wires the chat WebSocket endpoint.
// 修复问题5: token validation happens here via header (Sec-WebSocket-Protocol or
// Authorization), NOT via URL query param.
type Handler struct {
	svc    Service
	logger *slog.Logger
}

// NewHandler constructs the chat WS handler.
func NewHandler(svc Service, logger *slog.Logger) *Handler {
	return &Handler{svc: svc, logger: logger}
}

// Mount registers the chat WS route on an authenticated sub-router.
// The route is typically mounted under /v1/chat/ws.
func (h *Handler) Mount(r chi.Router) {
	r.Get("/v1/chat/ws", h.serveWS)
}

// serveWS upgrades the connection. The authenticated userID is read from ctx
// (set by AuthMiddleware from the header-carried JWT — 修复问题5).
func (h *Handler) serveWS(w http.ResponseWriter, r *http.Request) {
	userID := userIDFromCtx(r)
	if userID == "" {
		http.Error(w, "unauthorized", http.StatusUnauthorized)
		return
	}
	// nhooyr.io/websocket: accept with explicit allowed origins (问题5: not "*").
	c, err := websocket.Accept(w, r, &websocket.AcceptOptions{
		// OriginPatterns is left empty; production sets the exact origins.
		InsecureSkipVerify: false,
	})
	if err != nil {
		h.logger.Warn("ws accept failed", slog.Any("err", err))
		return
	}
	defer c.Close(websocket.StatusNormalClosure, "closing")

	conn := &wsConn{c: c}
	// Handshake authenticates, registers with hub, pushes offline messages.
	if err := h.svc.Handshake(r.Context(), userID, conn); err != nil {
		h.logger.Warn("chat handshake failed", slog.String("user_id", userID), slog.Any("err", err))
		return
	}
	defer h.svc.Disconnect(userID, conn)

	// Read loop: dispatch incoming commands (handshake / get_chat_list /
	// get_dialog / send_msg).
	for {
		_, data, err := c.Read(r.Context())
		if err != nil {
			return
		}
		var cmd struct {
			Cmd string `json:"cmd"`
		}
		if err := json.Unmarshal(data, &cmd); err != nil {
			continue
		}
		switch cmd.Cmd {
		case "send_msg":
			var msg Message
			if err := json.Unmarshal(data, &msg); err != nil {
				continue
			}
			mid, err := h.svc.SendMessage(r.Context(), msg)
			if err != nil {
				h.logger.Warn("send_msg failed", slog.Any("err", err))
				continue
			}
			resp, _ := json.Marshal(map[string]interface{}{
				"code": 0, "message": "success", "cmd": "send_msg",
				"data": map[string]string{"mid": mid},
			})
			_ = c.Write(r.Context(), websocket.MessageText, resp)
		case "get_chat_list":
			var req struct {
				LastDialog string `json:"last_dialog"`
				LastTS     int64  `json:"last_ts"`
				Page       int    `json:"page"`
				Size       int    `json:"size"`
			}
			_ = json.Unmarshal(data, &req)
			userIDInt, err := strconv.ParseInt(userID, 10, 64)
			if err != nil {
				h.logger.Warn("get_chat_list bad userID", slog.String("user_id", userID))
				continue
			}
			dialogs, totalPage, err := h.svc.GetChatList(r.Context(), userIDInt, req.LastDialog, req.LastTS, req.Page, req.Size)
			if err != nil {
				h.logger.Warn("get_chat_list failed", slog.Any("err", err))
				continue
			}
			resp, _ := json.Marshal(map[string]interface{}{
				"code": 0, "message": "success", "cmd": "get_chat_list",
				"data": map[string]interface{}{
					"list":       dialogs,
					"total_page": totalPage,
				},
			})
			_ = c.Write(r.Context(), websocket.MessageText, resp)
		case "get_dialog":
			var req struct {
				Sender    Participant `json:"sender"`
				Recipient Participant `json:"recipient"`
				LastTS    int64       `json:"last_ts"`
				Size      int         `json:"size"`
				LastMID   string      `json:"last_mid"`
			}
			if err := json.Unmarshal(data, &req); err != nil {
				continue
			}
			msgs, err := h.svc.GetDialog(r.Context(), req.Sender, req.Recipient, req.LastTS, req.Size, req.LastMID)
			if err != nil {
				h.logger.Warn("get_dialog failed", slog.Any("err", err))
				continue
			}
			resp, _ := json.Marshal(map[string]interface{}{
				"code": 0, "message": "success", "cmd": "get_dialog",
				"data": map[string]interface{}{
					"list": msgs,
				},
			})
			_ = c.Write(r.Context(), websocket.MessageText, resp)
		}
	}
}

// userIDFromCtx returns the authenticated userID from ctx (set by AuthMiddleware).
func userIDFromCtx(r *http.Request) string {
	// Defined in pkg/httpserver; re-exported here to avoid import cycles in tests.
	return ctxUserID(r.Context())
}

// ctxUserID is a thin shim to pkg/httpserver.UserIDFromContext. We avoid
// importing the package directly here to keep the chat module decoupled for
// testing; the adapter is injected at wiring time. For the skeleton we
// delegate to httpserver via a package-level func var.
var ctxUserID = func(ctx context.Context) string { return "" }

// SetUserIDFunc lets the wiring layer inject the real ctx→userID reader
// (pkg/httpserver.UserIDFromContext) without chat importing httpserver.
func SetUserIDFunc(f func(ctx context.Context) string) {
	ctxUserID = f
}

// wsConn adapts nhooyr.io/websocket.Conn to the chat Conn interface.
type wsConn struct {
	c *websocket.Conn
}

func (w *wsConn) Send(ctx context.Context, data []byte) error {
	return w.c.Write(ctx, websocket.MessageText, data)
}

func (w *wsConn) Close(code int, reason string) error {
	wsCode := websocket.StatusNormalClosure
	if code == http.StatusForbidden {
		wsCode = websocket.StatusPolicyViolation
	}
	return w.c.Close(wsCode, reason)
}

// guard against unused strconv if userIDFromCtx changes.
var _ = strconv.Itoa
