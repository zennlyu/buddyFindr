// Package chat implements the chat WebSocket hub and message persistence.
//
// 修复 PROJECT_REVIEW.md 问题5、20:
//   - token 通过握手时的 header（Sec-WebSocket-Protocol 或 Authorization）传递，
//     不再走 URL 查询参数（旧代码 ?token=xxx 会泄露到日志/历史）。
//   - sessions = Map[userID]Set[conn]，支持多设备；旧代码按 petId 映射会互相覆盖。
//   - 离线消息：写入 chat_messages 表（delivered=FALSE），接收方上线时推送并标记。
//   - 横向扩展：通过 Redis pub/sub 跨实例投递（见 pkg/ws Hub.Broadcast）。
package chat

import (
	"context"
)

// Participant identifies one side of a dialog.
type Participant struct {
	UserID int64  `json:"userid"`
	PetID  int64  `json:"pet_id"`
	Name   string `json:"name"`
	Avt    string `json:"avt"`
}

// Message is a chat message.
type Message struct {
	MID       string      `json:"mid"`
	Sender    Participant `json:"sender"`
	Recipient Participant `json:"recipient"`
	MsgType   string      `json:"msg_type"`
	Msg       interface{} `json:"msg"`
	Send      bool        `json:"send"`
	TS        int64       `json:"ts"`
}

// TextPayload is the msg body for msg_type=text.
type TextPayload struct {
	Text string `json:"text"`
}

// ImageAttachment is one element of the attachments array for msg_type=image.
type ImageAttachment struct {
	Type    string      `json:"type"` // "image"
	Payload interface{} `json:"payload"`
}

// Dialog is a chat list entry.
type Dialog struct {
	Sender     Participant `json:"sender"`
	Recipient  Participant `json:"recipient"`
	LatestMsg  string      `json:"latest_msg"`
	UnreadFlag bool        `json:"unread_flag"`
	TS         int64       `json:"ts"`
}

// Repository is the storage interface.
type Repository interface {
	// SendMessage persists a message. If the recipient is offline (delivered=false),
	// the hub will deliver it on connect (修复问题20: 离线消息).
	SendMessage(ctx context.Context, msg Message) (string, error)
	GetChatList(ctx context.Context, userID int64, lastDialog string, lastTS int64, page, size int) (dialogs []*Dialog, totalPage int, err error)
	GetDialog(ctx context.Context, sender, recipient Participant, lastTS int64, size int, lastMID string) ([]*Message, error)
	ListUndelivered(ctx context.Context, userID int64) ([]*Message, error)
	MarkDelivered(ctx context.Context, mid string) error
}

// Hub is the minimal interface chat needs from the WS hub (see pkg/ws.Hub).
type Hub interface {
	SendToUser(ctx context.Context, userID string, data []byte) int
	Register(userID string, c Conn) bool
	Unregister(userID string, c Conn)
}

// Conn is the chat-side WS connection interface (mirrors pkg/ws.Conn).
type Conn interface {
	Send(ctx context.Context, data []byte) error
	Close(code int, reason string) error
}

// Service is the chat business-logic interface.
type Service interface {
	// Handshake authenticates the connection via the header-validated userID
	// (validated at the WS accept step, not via URL). On success the conn is
	// registered with the hub and any undelivered messages are pushed.
	Handshake(ctx context.Context, userID string, conn Conn) error
	// Disconnect removes the conn from the hub (multi-device safe).
	Disconnect(userID string, conn Conn)
	SendMessage(ctx context.Context, msg Message) (string, error)
	GetChatList(ctx context.Context, userID int64, lastDialog string, lastTS int64, page, size int) ([]*Dialog, int, error)
	GetDialog(ctx context.Context, sender, recipient Participant, lastTS int64, size int, lastMID string) ([]*Message, error)
}
