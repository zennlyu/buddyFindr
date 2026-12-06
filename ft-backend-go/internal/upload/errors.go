package upload

import "errors"

// ErrInvalidPath is returned by storage implementations when a client-supplied
// component would escape the upload root. The service maps it to HTTP 400.
var ErrInvalidPath = errors.New("invalid path component")
