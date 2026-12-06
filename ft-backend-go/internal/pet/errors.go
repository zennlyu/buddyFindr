package pet

import (
	"net/http"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// Domain errors are canonical AppErrors so the HTTP boundary maps them without
// per-handler translation. Services may wrap them with %w.
var (
	// ErrNotFound is returned when a pet cannot be found.
	ErrNotFound = httpserver.NewAppError(http.StatusNotFound, "PET_NOT_FOUND", "pet not found", nil)
	// ErrForbidden is returned when the caller does not own the pet.
	ErrForbidden = httpserver.ErrForbidden
	// ErrInvalidVCode is returned when the delete confirmation code is missing
	// or does not match the caller's contact target.
	ErrInvalidVCode = httpserver.NewAppError(
		http.StatusBadRequest, "INVALID_VCODE", "invalid verification code", nil)
)
