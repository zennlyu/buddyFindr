package device

import (
	"strconv"
	"time"

	"github.com/google/uuid"
)

// newPicID generates a fresh UUID for a snapshot pic.
func newPicID() string {
	return uuid.NewString()
}

// nowEpoch returns the current unix timestamp in seconds.
func nowEpoch() int64 {
	return time.Now().Unix()
}

// itoa converts an int64 to its decimal string form.
func itoa(v int64) string {
	return strconv.FormatInt(v, 10)
}
