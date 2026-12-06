package httpserver

import (
	"encoding/json"
	"io"
	"net/http"
	"strconv"

	"github.com/go-chi/chi/v5"
	"github.com/go-playground/validator/v10"
)

// UserIDFromRequest returns the authenticated numeric user ID injected by
// AuthMiddleware. It is the single way handlers may obtain the caller identity;
// returning 0 means the request was not authenticated.
func UserIDFromRequest(r *http.Request) int64 {
	id, _ := strconv.ParseInt(UserIDFromContext(r.Context()), 10, 64)
	return id
}

// PathID parses a numeric chi URL parameter.
func PathID(r *http.Request, name string) (int64, error) {
	return strconv.ParseInt(chi.URLParam(r, name), 10, 64)
}

// DecodeJSON decodes and validates a JSON request body, returning a canonical
// AppError (HTTP 400) on malformed input, 413 when the body exceeds
// MaxJSONBodyBytes, or 400 with VALIDATION_FAILED.
func DecodeJSON(r *http.Request, v *validator.Validate, dst interface{}) error {
	body, err := io.ReadAll(io.LimitReader(r.Body, MaxJSONBodyBytes+1))
	if err != nil {
		return ErrBadRequest
	}
	if len(body) > MaxJSONBodyBytes {
		return ErrPayloadTooLarge
	}
	if err := json.Unmarshal(body, dst); err != nil {
		return ErrBadRequest
	}
	if err := v.Struct(dst); err != nil {
		return NewAppError(http.StatusBadRequest, "VALIDATION_FAILED", err.Error(), err)
	}
	return nil
}
