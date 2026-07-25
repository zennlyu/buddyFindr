package user

import "errors"

// ErrNotFound is returned when a user cannot be found.
var ErrNotFound = errors.New("user not found")
