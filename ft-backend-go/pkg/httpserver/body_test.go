package httpserver

import (
	"bytes"
	"encoding/json"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/go-playground/validator/v10"
)

func discardLogger() *slog.Logger {
	return slog.New(slog.NewTextHandler(io.Discard, nil))
}

func TestSignMiddlewareRejectsOversizedBody(t *testing.T) {
	mw := SignMiddleware("secret", discardLogger())
	body := bytes.Repeat([]byte("a"), MaxJSONBodyBytes+1)
	req := httptest.NewRequest(http.MethodPost, "/v1/pet", bytes.NewReader(body))
	req.Header.Set("FC-Sign", "irrelevant")
	rec := httptest.NewRecorder()

	mw(http.HandlerFunc(func(http.ResponseWriter, *http.Request) {
		t.Fatal("handler must not run for an oversized body")
	})).ServeHTTP(rec, req)

	if rec.Code != http.StatusRequestEntityTooLarge {
		t.Fatalf("status = %d, want 413", rec.Code)
	}
	var env StandardResponse
	if err := json.Unmarshal(rec.Body.Bytes(), &env); err != nil {
		t.Fatalf("decode: %v", err)
	}
	if env.Reason != "PAYLOAD_TOO_LARGE" {
		t.Fatalf("reason = %q, want PAYLOAD_TOO_LARGE", env.Reason)
	}
}

func TestDecodeJSONRejectsOversizedBody(t *testing.T) {
	var dst struct{}
	req := httptest.NewRequest(http.MethodPost, "/v1/x",
		bytes.NewReader(bytes.Repeat([]byte("a"), MaxJSONBodyBytes+1)))
	if err := DecodeJSON(req, validator.New(), &dst); err != ErrPayloadTooLarge {
		t.Fatalf("err = %v, want ErrPayloadTooLarge", err)
	}
}
