package user

import (
	"encoding/json"
	"net/http"

	"github.com/go-playground/validator/v10"
)

// decodeJSON reads + validates the JSON body. Returns an httpserver.AppError
// on failure so RespondError handles it uniformly.
func decodeJSON(r *http.Request, v *validator.Validate, dst interface{}) error {
	if err := json.NewDecoder(r.Body).Decode(dst); err != nil {
		return appBadRequest()
	}
	if err := v.Struct(dst); err != nil {
		return appValidation(err)
	}
	return nil
}
