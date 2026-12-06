package social

import (
	"net/http"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// ErrSelfTarget is returned when a pet tries to follow/block itself. It is an
// HTTP-ready sentinel so the handler surfaces 400 instead of 500.
var ErrSelfTarget = httpserver.NewAppError(
	http.StatusBadRequest, "SELF_TARGET", "cannot follow or block self", nil)
