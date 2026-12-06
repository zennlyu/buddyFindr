package httpserver

import (
	"bytes"
	"io"
	"net/http"
)

// MaxJSONBodyBytes caps every signed JSON request body. Multipart uploads are
// mounted outside SignMiddleware and enforce their own limit.
const MaxJSONBodyBytes = 1 << 20 // 1 MiB

// readAndRestoreBody reads r.Body fully (up to MaxJSONBodyBytes) and restores
// it so downstream handlers can read it again.
func readAndRestoreBody(r *http.Request) ([]byte, error) {
	if r.Body == nil {
		return []byte{}, nil
	}
	body, err := io.ReadAll(io.LimitReader(r.Body, MaxJSONBodyBytes+1))
	if err != nil {
		return nil, err
	}
	_ = r.Body.Close()
	if len(body) > MaxJSONBodyBytes {
		return nil, ErrPayloadTooLarge
	}
	r.Body = io.NopCloser(bytes.NewReader(body))
	return body, nil
}
