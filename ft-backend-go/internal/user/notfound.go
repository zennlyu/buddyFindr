package user

import (
	"net/http"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// ErrNotFound is returned when a user cannot be found. It is HTTP-ready so the
// handler surfaces 404 instead of 500.
var ErrNotFound = httpserver.NewAppError(
	http.StatusNotFound, "USER_NOT_FOUND", "user not found", nil)
