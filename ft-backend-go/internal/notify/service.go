// Package notify implements FCM push notifications and the device-notification
// WebSocket (separate from chat). The device WS delivers collar events
// (battery, online/offline, snapshot complete, registration, etc.).
package notify

import (
	"context"
)

// DeviceEvent is a notification pushed to a device over the notify WS.
type DeviceEvent struct {
	CID  string `json:"cid"`
	Seq  int64  `json:"seq"`
	Cmd  int    `json:"cmd"`  // device op code (see API.md §六)
	Code int    `json:"code"` // 0: success; other: failure
	Msg  string `json:"msg"`
}

// PushMessage is an official FCM push message.
type PushMessage struct {
	Title    string `json:"title"`
	Text     string `json:"text"`
	ImageURL string `json:"image_url"`
	TS       int64  `json:"ts"`
}

// Repository is the storage interface for persisted push messages.
type Repository interface {
	SavePushMessage(ctx context.Context, pid string, userID int64, msg PushMessage, ts int64) error
	ListPushMessages(ctx context.Context, pid string, page, size int) ([]*PushMessage, error)
}

// FCMClient sends push notifications via Firebase Cloud Messaging.
type FCMClient interface {
	Send(ctx context.Context, fcmToken string, msg PushMessage) error
}

// Hub is the minimal WS hub interface notify needs.
type Hub interface {
	SendToUser(ctx context.Context, userID string, data []byte) int
	Register(userID string, c Conn) bool
	Unregister(userID string, c Conn)
}

// Conn is the notify-side WS connection interface.
type Conn interface {
	Send(ctx context.Context, data []byte) error
	Close(code int, reason string) error
}

// Service is the notify business-logic interface.
type Service interface {
	// PushToDevice sends a device event to all online connections of userID.
	PushToDevice(ctx context.Context, userID string, event DeviceEvent) error
	// SendOfficial pushes an official message via FCM and persists it.
	SendOfficial(ctx context.Context, fcmToken, pid string, userID int64, msg PushMessage) error
	ListPushMessages(ctx context.Context, pid string, page, size int) ([]*PushMessage, error)
	// Handshake registers a notify WS connection (token via header, 问题5).
	Handshake(ctx context.Context, userID string, conn Conn) error
	Disconnect(userID string, conn Conn)
}
