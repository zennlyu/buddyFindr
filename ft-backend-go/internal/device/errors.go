package device

import (
	"net/http"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// Domain errors are canonical AppErrors so the HTTP boundary maps them without
// per-handler translation.
var (
	// ErrForbidden is returned when the caller does not own the device.
	ErrForbidden = httpserver.NewAppError(http.StatusForbidden, "FORBIDDEN", "forbidden: device does not belong to user", nil)
	// ErrNotFound is returned when a collar or related resource cannot be found.
	ErrNotFound = httpserver.NewAppError(http.StatusNotFound, "COLLAR_NOT_FOUND", "collar not found", nil)
	// ErrInvalidVCode is returned when the verification code is missing or wrong.
	ErrInvalidVCode = httpserver.ErrUnauthorized
)
