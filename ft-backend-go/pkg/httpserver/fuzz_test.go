package httpserver

import (
	"bytes"
	"io"
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/go-playground/validator/v10"
)

// FuzzDecodeJSON exercises the request decoder with arbitrary bodies. The
// contract is "never panic"; errors are mapped to HTTP errors by callers.
func FuzzDecodeJSON(f *testing.F) {
	for _, seed := range [][]byte{
		[]byte(`{"a":1}`),
		[]byte(`{}`),
		[]byte(`null`),
		[]byte(`{"a":"not-an-int"}`),
		[]byte(` {`),
		{},
	} {
		f.Add(seed)
	}
	v := validator.New()
	f.Fuzz(func(t *testing.T, body []byte) {
		req := httptest.NewRequest(http.MethodPost, "/v1/test", bytes.NewReader(body))
		var dst struct {
			A int `json:"a"`
		}
		_ = DecodeJSON(req, v, &dst)
	})
}

// FuzzSignMiddleware feeds arbitrary bodies and FC-Sign values; malformed
// input must produce a 4xx/5xx response, never a panic.
func FuzzSignMiddleware(f *testing.F) {
	f.Add([]byte(`{"a":1}`), "")
	f.Add([]byte(`{}`), "deadbeef")
	f.Add([]byte{}, "00")
	f.Fuzz(func(t *testing.T, body []byte, signature string) {
		mw := SignMiddleware(testSignSecret, discardLogger())
		req := httptest.NewRequest(http.MethodPost, "/v1/test", bytes.NewReader(body))
		if signature != "" {
			req.Header.Set("FC-Sign", signature)
		}
		rec := httptest.NewRecorder()
		mw(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			_, _ = io.Copy(io.Discard, r.Body)
			w.WriteHeader(http.StatusNoContent)
		})).ServeHTTP(rec, req)
		switch rec.Code {
		case http.StatusNoContent, http.StatusUnauthorized,
			http.StatusBadRequest, http.StatusRequestEntityTooLarge:
		default:
			t.Fatalf("unexpected status %d", rec.Code)
		}
	})
}
