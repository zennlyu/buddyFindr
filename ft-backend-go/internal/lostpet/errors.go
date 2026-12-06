package lostpet

import (
	"net/http"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// Domain errors are canonical AppErrors so the HTTP boundary maps them without
// per-handler translation.
var (
	// ErrInvalidStatus rejects statuses outside the LOST/RETURNED set.
	ErrInvalidStatus = httpserver.NewAppError(
		http.StatusBadRequest, "INVALID_STATUS", "status must be LOST or RETURNED", nil)
	// ErrForbidden is returned when an operation is not permitted.
	ErrForbidden = httpserver.NewAppError(http.StatusForbidden, "FORBIDDEN", "forbidden", nil)
	// ErrNotFound is returned when a lost-pet record cannot be found.
	ErrNotFound = httpserver.NewAppError(http.StatusNotFound, "LOST_PET_NOT_FOUND", "lost pet not found", nil)
)
