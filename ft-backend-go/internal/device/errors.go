package device

import "errors"

// ErrForbidden is returned when an operation is not permitted for the caller.
var ErrForbidden = errors.New("forbidden: device does not belong to user")

// ErrInvalidVCode is returned when the verification code is missing or wrong.
var ErrInvalidVCode = errors.New("invalid verification code")
