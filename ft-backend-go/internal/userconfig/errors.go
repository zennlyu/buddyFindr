package userconfig

import (
	"net/http"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// ErrNotFound is returned when the user does not exist. It is HTTP-ready so the
// handler surfaces 404 instead of 500.
var ErrNotFound = httpserver.NewAppError(
	http.StatusNotFound, "CONFIG_NOT_FOUND", "user config not found", nil)
