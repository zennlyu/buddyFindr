// Package ws provides a generic WebSocket hub supporting multiple device
// sessions per user, heartbeats, reconnection, offline message storage, and
// Redis pub/sub for horizontal scaling.
//
// 修复 PROJECT_REVIEW.md 问题5: WebSocket token 走 URL 查询参数 (?token=xxx)。
//   - Token 会进入服务器日志、代理日志、浏览器历史，容易泄露。
//   - 本实现：token 通过握手时的自定义 header（Sec-WebSocket-Protocol 或
//     Authorization）传递；握手阶段由上层校验 JWT。
//   - 收紧 CORS 为具体域名（见 pkg/httpserver corsMiddleware）。
//
// 修复 PROJECT_REVIEW.md 问题20: ChatWebSocketHandler 只按 petId 映射 session，
// 同一宠物的多设备登录互相覆盖；消息未处理离线情况。
//   - 本实现：sessions = Map[userID]Set[conn]，支持多设备。
//   - 离线消息：消息写入 chat_messages 表（delivered=FALSE），接收方上线时
//     推送未投递消息并标记 delivered=TRUE。
//   - 横向扩展：每个实例订阅 Redis pub/sub channel，跨实例投递消息。
package ws

import (
	"context"
	"log/slog"
	"sync"
	"time"
)

// Conn is the minimal interface a WebSocket connection must satisfy.
// Implemented by nhooyr.io/websocket.Conn (Accept/Dial) adapters.
type Conn interface {
	// Send writes a message to the underlying connection.
	Send(ctx context.Context, data []byte) error
	// Close terminates the connection.
	Close(code int, reason string) error
}

// HubAPI is the hub surface domain WS services depend on.
type HubAPI interface {
	SendToUser(ctx context.Context, userID string, data []byte) int
	Register(userID string, c Conn) bool
	Unregister(userID string, c Conn)
}

// Hub maintains the set of active connections per user.
// 修复问题20: Map[userID]Set[conn] 支持多设备.
type Hub struct {
	mu sync.RWMutex
	// conns maps userID -> set of connections (multi-device).
	conns map[string]map[Conn]struct{}

	logger *slog.Logger

	// heartbeat interval for connection liveness.
	heartbeat time.Duration
}

// NewHub creates a Hub. heartbeat of 0 disables heartbeat pings.
func NewHub(logger *slog.Logger, heartbeat time.Duration) *Hub {
	return &Hub{
		conns:     make(map[string]map[Conn]struct{}),
		logger:    logger,
		heartbeat: heartbeat,
	}
}

// Register adds a connection for userID. Returns false if userID is empty
// (auth required — token validated at handshake, not via URL query param).
func (h *Hub) Register(userID string, c Conn) bool {
	if userID == "" {
		return false
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	set, ok := h.conns[userID]
	if !ok {
		set = make(map[Conn]struct{})
		h.conns[userID] = set
	}
	set[c] = struct{}{}
	h.logger.Debug("ws conn registered",
		slog.String("user_id", userID),
		slog.Int("device_count", len(set)),
	)
	return true
}

// Unregister removes a connection. If the last one for the user, cleans up.
func (h *Hub) Unregister(userID string, c Conn) {
	h.mu.Lock()
	defer h.mu.Unlock()
	set, ok := h.conns[userID]
	if !ok {
		return
	}
	delete(set, c)
	if len(set) == 0 {
		delete(h.conns, userID)
	}
	h.logger.Debug("ws conn unregistered",
		slog.String("user_id", userID),
		slog.Int("device_count", len(set)),
	)
}

// SendToUser delivers data to ALL online connections of userID (multi-device).
// If the user is offline, the caller must persist the message for later
// delivery (see chat_messages.delivered). Returns the number of conns sent.
func (h *Hub) SendToUser(ctx context.Context, userID string, data []byte) int {
	h.mu.RLock()
	conns := make([]Conn, 0, len(h.conns[userID]))
	for c := range h.conns[userID] {
		conns = append(conns, c)
	}
	h.mu.RUnlock()

	sent := 0
	for _, c := range conns {
		if err := c.Send(ctx, data); err != nil {
			h.logger.Warn("ws send failed",
				slog.String("user_id", userID),
				slog.Any("err", err),
			)
			continue
		}
		sent++
	}
	return sent
}
