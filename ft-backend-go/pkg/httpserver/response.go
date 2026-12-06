// Package httpserver assembles the chi router, middleware chain, graceful
// shutdown, and provides a unified StandardResponse + AppError type.
package httpserver

import (
	"encoding/json"
	"errors"
	"log/slog"
	"net/http"
)

// StandardResponse is the single envelope for all API responses.
// 修复 PROJECT_REVIEW.md 问题17: 统一响应格式 {code, reason, message, data}
type StandardResponse struct {
	Code    int         `json:"code"`
	Reason  string      `json:"reason"`
	Message string      `json:"message"`
	Data    interface{} `json:"data,omitempty"`
}

// AppError is the canonical application error type.
// 修复 PROJECT_REVIEW.md 问题19: 对外只暴露安全的 Message；
// 内部 Detail 只写入日志，绝不返回给客户端。
type AppError struct {
	Code    int    // HTTP status code
	Reason  string // machine-readable reason token (e.g. UNAUTHORIZED)
	Message string // safe, user-facing message (returned to client)
	Err     error  // underlying error (logged only, never serialized)
}

func (e *AppError) Error() string {
	if e.Err != nil {
		return e.Reason + ": " + e.Err.Error()
	}
	return e.Reason
}

func (e *AppError) Unwrap() error { return e.Err }

// NewAppError constructs an AppError with a safe message.
func NewAppError(code int, reason, message string, err error) *AppError {
	return &AppError{Code: code, Reason: reason, Message: message, Err: err}
}

// Sentinel errors mapped to standard responses.
var (
	ErrUnauthorized    = &AppError{Code: http.StatusUnauthorized, Reason: "UNAUTHORIZED", Message: "authentication required"}
	ErrForbidden       = &AppError{Code: http.StatusForbidden, Reason: "FORBIDDEN", Message: "access denied"}
	ErrBadRequest      = &AppError{Code: http.StatusBadRequest, Reason: "BAD_REQUEST", Message: "invalid request"}
	ErrNotFound        = &AppError{Code: http.StatusNotFound, Reason: "NOT_FOUND", Message: "resource not found"}
	ErrInternal        = &AppError{Code: http.StatusInternalServerError, Reason: "INTERNAL", Message: "internal server error"}
	ErrPayloadTooLarge = &AppError{Code: http.StatusRequestEntityTooLarge, Reason: "PAYLOAD_TOO_LARGE", Message: "request body too large"}
)

// writeJSON writes data as JSON.
func writeJSON(w http.ResponseWriter, status int, v interface{}) {
	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	w.WriteHeader(status)
	if v != nil {
		_ = json.NewEncoder(w).Encode(v)
	}
}

// RespondOK writes a 200 StandardResponse with data.
func RespondOK(w http.ResponseWriter, data interface{}) {
	writeJSON(w, http.StatusOK, StandardResponse{
		Code: 0, Reason: "OK", Message: "success", Data: data,
	})
}

// RespondError writes an error StandardResponse.
// 修复问题19: the client only sees Message; the internal Err is logged.
func RespondError(w http.ResponseWriter, r *http.Request, logger *slog.Logger, err error) {
	var appErr *AppError
	if !errors.As(err, &appErr) {
		// Unknown error → treat as internal; never leak raw message.
		appErr = &AppError{
			Code:    http.StatusInternalServerError,
			Reason:  "INTERNAL",
			Message: "internal server error",
			Err:     err,
		}
	}

	// Log the full detail (including underlying Err) server-side only.
	logger.Error("request failed",
		slog.String("request_id", reqIDFrom(r)),
		slog.String("method", r.Method),
		slog.String("path", r.URL.Path),
		slog.String("reason", appErr.Reason),
		slog.Int("status", appErr.Code),
		slog.Any("err", err),
	)

	writeJSON(w, appErr.Code, StandardResponse{
		Code:    appErr.Code,
		Reason:  appErr.Reason,
		Message: appErr.Message, // safe message
	})
}
