package social

import "errors"

// ErrSelfTarget is returned when a pet tries to follow/block itself.
var ErrSelfTarget = errors.New("cannot follow or block self")
