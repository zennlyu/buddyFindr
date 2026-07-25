package secpass

import "errors"

// ErrMismatch is returned by Verify when the plaintext does not match the
// stored bcrypt hash. Callers should map this to their own authz error.
var ErrMismatch = errors.New("password mismatch")
