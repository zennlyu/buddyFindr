package user

import (
	"net/http"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// appBadRequest returns the standard bad-request AppError.
func appBadRequest() error {
	return httpserver.ErrBadRequest
}

// appValidation returns a validation AppError wrapping err.
func appValidation(err error) error {
	return httpserver.NewAppError(http.StatusBadRequest, "VALIDATION_FAILED", err.Error(), err)
}
