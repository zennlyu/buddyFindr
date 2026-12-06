package chat

import (
	"context"
	"encoding/json"
	"strconv"
)

// service implements Service.
type service struct {
	repo Repository
	hub  Hub
}

// NewService constructs a chat Service.
func NewService(repo Repository, hub Hub) Service {
	return &service{repo: repo, hub: hub}
}

// Handshake authenticates and registers the connection, then pushes any
// offline (undelivered) messages. 修复问题20: 离线消息上线推送.
func (s *service) Handshake(ctx context.Context, userID string, conn Conn) error {
	if !s.hub.Register(userID, conn) {
		return ErrUnauthorized
	}
	// Deliver any messages that arrived while the user was offline.
	pending, err := s.repo.ListUndelivered(ctx, mustInt(userID))
	if err != nil {
		return err
	}
	for _, m := range pending {
		data, _ := json.Marshal(pushMsgEnvelope{Cmd: "push_msg", Data: pushMsgData{List: []*Message{m}}})
		if s.hub.SendToUser(ctx, userID, data) > 0 {
			_ = s.repo.MarkDelivered(ctx, m.MID)
		}
	}
	return nil
}

// SendMessage persists the message then attempts real-time delivery. If the
// recipient is offline, the message stays delivered=false until they connect.
func (s *service) SendMessage(ctx context.Context, msg Message) (string, error) {
	mid, err := s.repo.SendMessage(ctx, msg)
	if err != nil {
		return "", err
	}
	msg.MID = mid
	data, _ := json.Marshal(pushMsgEnvelope{Cmd: "push_msg", Data: pushMsgData{List: []*Message{&msg}}})
	// Attempt delivery to all online devices of the recipient (multi-device).
	if s.hub.SendToUser(ctx, strconv.FormatInt(msg.Recipient.UserID, 10), data) > 0 {
		_ = s.repo.MarkDelivered(ctx, mid)
	}
	return mid, nil
}

func (s *service) GetChatList(ctx context.Context, userID int64, lastDialog string, lastTS int64, page, size int) ([]*Dialog, int, error) {
	return s.repo.GetChatList(ctx, userID, lastDialog, lastTS, page, size)
}

func (s *service) GetDialog(ctx context.Context, sender, recipient Participant, lastTS int64, size int, lastMID string) ([]*Message, error) {
	return s.repo.GetDialog(ctx, sender, recipient, lastTS, size, lastMID)
}

func mustInt(s string) int64 {
	v, _ := strconv.ParseInt(s, 10, 64)
	return v
}

// Disconnect removes the conn from the hub (multi-device safe). 修复问题20.
func (s *service) Disconnect(userID string, conn Conn) {
	s.hub.Unregister(userID, conn)
}

// pushMsgEnvelope mirrors the API push_msg command.
type pushMsgEnvelope struct {
	Cmd  string      `json:"cmd"`
	Data pushMsgData `json:"data"`
}

type pushMsgData struct {
	List []*Message `json:"list"`
}
