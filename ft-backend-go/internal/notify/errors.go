package notify

import "errors"

// ErrUnauthorized is returned when a handshake lacks a valid userID.
var ErrUnauthorized = errors.New("unauthorized: handshake required")
