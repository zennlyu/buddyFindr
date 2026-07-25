package chat

import (
	"context"
	"encoding/json"
	"fmt"
	"math"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"
)

// pgRepo is a pgxpool-backed implementation of the chat Repository.
type pgRepo struct {
	pool *pgxpool.Pool
}

// NewRepository constructs a pgxpool-backed chat repository.
func NewRepository(pool *pgxpool.Pool) Repository {
	return &pgRepo{pool: pool}
}

// SendMessage persists a message and updates the per-user dialog caches for
// both directions. The recipient's dialog row is flagged unread.
// 修复问题20: 离线消息入库 (delivered=FALSE)，上线时由 Handshake 推送.
func (r *pgRepo) SendMessage(ctx context.Context, msg Message) (string, error) {
	mid := uuid.NewString()
	msgBytes, err := json.Marshal(msg.Msg)
	if err != nil {
		return "", fmt.Errorf("chat send_msg marshal: %w", err)
	}
	if _, err := r.pool.Exec(ctx,
		`INSERT INTO chat_messages (mid, sender_uid, sender_pid, recipient_uid, recipient_pid, msg_type, msg, ts, delivered)
		 VALUES ($1, $2, $3, $4, $5, $6, $7, $8, FALSE)`,
		mid, msg.Sender.UserID, nullablePID(msg.Sender.PetID),
		msg.Recipient.UserID, nullablePID(msg.Recipient.PetID),
		msg.MsgType, msgBytes, msg.TS); err != nil {
		return "", fmt.Errorf("chat send_msg insert: %w", err)
	}

	latest := latestMsgText(msg)
	// Sender's dialog row: the conversation is read (own message), no unread.
	if err := r.upsertDialog(ctx, msg.Sender.UserID, msg.Recipient.UserID, latest, msg.TS, false); err != nil {
		return "", err
	}
	// Recipient's dialog row: a new unread message arrived.
	if err := r.upsertDialog(ctx, msg.Recipient.UserID, msg.Sender.UserID, latest, msg.TS, true); err != nil {
		return "", err
	}
	return mid, nil
}

// upsertDialog inserts or updates a chat_dialogs row for one direction.
func (r *pgRepo) upsertDialog(ctx context.Context, userID, peerUID int64, latestMsg string, ts int64, unread bool) error {
	_, err := r.pool.Exec(ctx,
		`INSERT INTO chat_dialogs (user_id, peer_uid, latest_msg, latest_ts, unread_flag)
		 VALUES ($1, $2, $3, $4, $5)
		 ON CONFLICT (user_id, peer_uid) DO UPDATE
		   SET latest_msg = EXCLUDED.latest_msg,
		       latest_ts = EXCLUDED.latest_ts,
		       unread_flag = EXCLUDED.unread_flag,
		       updated_at = now()`,
		userID, peerUID, latestMsg, ts, unread)
	if err != nil {
		return fmt.Errorf("chat upsert dialog: %w", err)
	}
	return nil
}

// GetChatList returns a page of the user's dialogs, newest first. Peer
// participant metadata (name/avt) is joined from users + their first pet.
func (r *pgRepo) GetChatList(ctx context.Context, userID int64, lastDialog string, lastTS int64, page, size int) ([]*Dialog, int, error) {
	if page < 1 {
		page = 1
	}
	if size < 10 {
		size = 10
	}
	if size > 50 {
		size = 50
	}
	offset := (page - 1) * size

	var total int64
	countQ := `SELECT count(*) FROM chat_dialogs WHERE user_id = $1`
	if lastTS > 0 {
		countQ += ` AND latest_ts < $2`
		if err := r.pool.QueryRow(ctx, countQ, userID, lastTS).Scan(&total); err != nil {
			return nil, 0, fmt.Errorf("chat list count: %w", err)
		}
	} else if err := r.pool.QueryRow(ctx, countQ, userID).Scan(&total); err != nil {
		return nil, 0, fmt.Errorf("chat list count: %w", err)
	}
	totalPage := 0
	if total > 0 {
		totalPage = int(math.Ceil(float64(total) / float64(size)))
	}

	q := `SELECT d.peer_uid, d.latest_msg, d.unread_flag, d.latest_ts,
	             COALESCE(p.name, u.name, ''), COALESCE(p.avt, u.avt, ''), COALESCE(p.id, 0)
	      FROM chat_dialogs d
	      JOIN users u ON u.id = d.peer_uid
	      LEFT JOIN LATERAL (
	          SELECT id, name, avt FROM pets WHERE user_id = d.peer_uid ORDER BY id LIMIT 1
	      ) p ON true
	      WHERE d.user_id = $1`
	args := []interface{}{userID}
	if lastTS > 0 {
		q += ` AND d.latest_ts < $2`
		args = append(args, lastTS)
	}
	q += ` ORDER BY d.latest_ts DESC`
	args = append(args, size, offset)
	q += fmt.Sprintf(` LIMIT $%d OFFSET $%d`, len(args)-1, len(args))

	rows, err := r.pool.Query(ctx, q, args...)
	if err != nil {
		return nil, 0, fmt.Errorf("chat list query: %w", err)
	}
	defer rows.Close()

	var out []*Dialog
	for rows.Next() {
		d := &Dialog{}
		var peerUID, petID int64
		var name, avt string
		if err := rows.Scan(&peerUID, &d.LatestMsg, &d.UnreadFlag, &d.TS, &name, &avt, &petID); err != nil {
			return nil, 0, fmt.Errorf("chat list scan: %w", err)
		}
		d.Sender = Participant{UserID: peerUID, PetID: petID, Name: name, Avt: avt}
		d.Recipient = Participant{UserID: userID}
		out = append(out, d)
	}
	return out, totalPage, rows.Err()
}

// GetDialog returns a page of the bidirectional conversation between two
// participants, newest first, older than lastTS (when provided).
func (r *pgRepo) GetDialog(ctx context.Context, sender, recipient Participant, lastTS int64, size int, lastMID string) ([]*Message, error) {
	if size <= 0 {
		size = 20
	}
	if size > 100 {
		size = 100
	}
	q := `SELECT mid, sender_uid, COALESCE(sender_pid,0), recipient_uid, COALESCE(recipient_pid,0),
	             msg_type, msg, ts
	      FROM chat_messages
	      WHERE ((sender_uid = $1 AND recipient_uid = $2) OR (sender_uid = $2 AND recipient_uid = $1))`
	args := []interface{}{sender.UserID, recipient.UserID}
	if lastTS > 0 {
		args = append(args, lastTS)
		q += fmt.Sprintf(` AND ts < $%d`, len(args))
	}
	args = append(args, size)
	q += fmt.Sprintf(` ORDER BY ts DESC LIMIT $%d`, len(args))

	rows, err := r.pool.Query(ctx, q, args...)
	if err != nil {
		return nil, fmt.Errorf("chat dialog query: %w", err)
	}
	defer rows.Close()

	var out []*Message
	for rows.Next() {
		m := &Message{}
		var senderUID, senderPID, recipientUID, recipientPID int64
		var msgBytes []byte
		if err := rows.Scan(&m.MID, &senderUID, &senderPID, &recipientUID, &recipientPID, &m.MsgType, &msgBytes, &m.TS); err != nil {
			return nil, fmt.Errorf("chat dialog scan: %w", err)
		}
		m.Sender = pickParticipant(senderUID, sender, recipient)
		m.Sender.PetID = senderPID
		m.Recipient = pickParticipant(recipientUID, sender, recipient)
		m.Recipient.PetID = recipientPID
		m.Msg = json.RawMessage(msgBytes)
		out = append(out, m)
	}
	return out, rows.Err()
}

// ListUndelivered returns up to 100 messages addressed to userID that have not
// yet been marked delivered (pushed on connect — 修复问题20).
func (r *pgRepo) ListUndelivered(ctx context.Context, userID int64) ([]*Message, error) {
	rows, err := r.pool.Query(ctx,
		`SELECT mid, sender_uid, COALESCE(sender_pid,0), recipient_uid, COALESCE(recipient_pid,0),
		        msg_type, msg, ts
		 FROM chat_messages
		 WHERE recipient_uid = $1 AND delivered = FALSE
		 ORDER BY ts ASC
		 LIMIT 100`, userID)
	if err != nil {
		return nil, fmt.Errorf("chat list undelivered: %w", err)
	}
	defer rows.Close()

	var out []*Message
	for rows.Next() {
		m := &Message{}
		var senderUID, senderPID, recipientUID, recipientPID int64
		var msgBytes []byte
		if err := rows.Scan(&m.MID, &senderUID, &senderPID, &recipientUID, &recipientPID, &m.MsgType, &msgBytes, &m.TS); err != nil {
			return nil, fmt.Errorf("chat list undelivered scan: %w", err)
		}
		m.Sender = Participant{UserID: senderUID, PetID: senderPID}
		m.Recipient = Participant{UserID: recipientUID, PetID: recipientPID}
		m.Msg = json.RawMessage(msgBytes)
		out = append(out, m)
	}
	return out, rows.Err()
}

// MarkDelivered flags a message as delivered to the recipient.
func (r *pgRepo) MarkDelivered(ctx context.Context, mid string) error {
	_, err := r.pool.Exec(ctx, `UPDATE chat_messages SET delivered = TRUE WHERE mid = $1`, mid)
	if err != nil {
		return fmt.Errorf("chat mark delivered: %w", err)
	}
	return nil
}

// latestMsgText derives a short preview string for a dialog row.
func latestMsgText(msg Message) string {
	if msg.MsgType == "text" {
		switch v := msg.Msg.(type) {
		case TextPayload:
			return v.Text
		case *TextPayload:
			return v.Text
		case map[string]interface{}:
			if t, ok := v["text"].(string); ok {
				return t
			}
		case string:
			return v
		}
		return ""
	}
	return "[image]"
}

// pickParticipant returns the passed participant whose UserID matches uid, so
// the row carries the correct name/avt; falls back to a minimal participant.
func pickParticipant(uid int64, a, b Participant) Participant {
	if a.UserID == uid {
		return a
	}
	if b.UserID == uid {
		return b
	}
	return Participant{UserID: uid}
}

// nullablePID returns a *int64 to insert NULL when the pet id is 0.
func nullablePID(pid int64) interface{} {
	if pid == 0 {
		return nil
	}
	return pid
}
