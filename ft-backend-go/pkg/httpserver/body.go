package httpserver

import (
	"bytes"
	"io"
	"net/http"
)

// readAndRestoreBody reads r.Body fully and restores it so downstream
// handlers can read it again. Returns the raw body bytes.
func readAndRestoreBody(r *http.Request) ([]byte, error) {
	if r.Body == nil {
		return []byte{}, nil
	}
	body, err := io.ReadAll(r.Body)
	if err != nil {
		return nil, err
	}
	_ = r.Body.Close()
	r.Body = io.NopCloser(bytes.NewReader(body))
	return body, nil
}
