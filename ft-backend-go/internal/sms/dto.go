package sms

import (
	"encoding/json"
	"net/http"

	"github.com/go-playground/validator/v10"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// smsDecodeJSON reads + validates the JSON body.
func smsDecodeJSON(r *http.Request, v *validator.Validate, dst interface{}) error {
	if err := json.NewDecoder(r.Body).Decode(dst); err != nil {
		return httpserver.ErrBadRequest
	}
	if err := v.Struct(dst); err != nil {
		return httpserver.NewAppError(http.StatusBadRequest, "VALIDATION_FAILED", err.Error(), err)
	}
	return nil
}
