package ws

import (
	"context"
	"sync/atomic"
	"time"

	"nhooyr.io/websocket"
)

// wsConn adapts a nhooyr.io/websocket.Conn to the ws.Conn interface.
// It owns the connection lifecycle: writes are serialized via the accept
// loop's read context, and Close terminates the underlying connection.
type wsConn struct {
	c      *websocket.Conn
	id     int64
	closed atomic.Bool
}

var nextConnID atomic.Int64

// newConn wraps a nhooyr.io/websocket.Conn.
func newConn(c *websocket.Conn) *wsConn {
	return &wsConn{id: nextConnID.Add(1), c: c}
}

// Send writes a text message to the underlying connection.
func (w *wsConn) Send(ctx context.Context, data []byte) error {
	if w.closed.Load() {
		return ErrConnClosed
	}
	// nhooyr.io/websocket rejects concurrent writes; the hub calls Send
	// outside the read loop, so use a short timeout to avoid blocking.
	writeCtx, cancel := context.WithTimeout(ctx, 10*time.Second)
	defer cancel()
	return w.c.Write(writeCtx, websocket.MessageText, data)
}

// Close terminates the connection with a normal closure code.
func (w *wsConn) Close(code int, reason string) error {
	if w.closed.Swap(true) {
		return nil // already closed
	}
	status := websocket.StatusCode(code)
	return w.c.Close(status, reason)
}

// ID returns a unique identifier for logging.
func (w *wsConn) ID() int64 { return w.id }

// ErrConnClosed is returned when writing to a closed connection.
var ErrConnClosed = errConnClosed{}

type errConnClosed struct{}

func (errConnClosed) Error() string { return "ws conn closed" }
