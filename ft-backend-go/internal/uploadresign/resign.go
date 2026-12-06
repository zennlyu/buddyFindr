// Package uploadresign builds signed /uploads/* URLs for persisted media paths.
// It is used by the SEC-07 backfill: stored legacy paths become capability URLs
// without changing the file layout.
package uploadresign

import (
	"net/url"
	"strconv"
	"strings"
	"time"

	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
)

// Sign returns raw unchanged when it is empty, already signed, or not an
// /uploads/ path. ttl<=0 creates a stable (non-expiring) URL.
func Sign(raw, secret string, ttl time.Duration, now time.Time) string {
	if raw == "" || secret == "" {
		return raw
	}
	u, err := url.Parse(raw)
	if err != nil || !strings.HasPrefix(u.Path, "/uploads/") {
		return raw
	}
	q := u.Query()
	if q.Get("sig") != "" {
		return raw
	}
	exp := int64(0)
	if ttl > 0 {
		exp = now.Add(ttl).Unix()
	}
	q.Set("exp", strconv.FormatInt(exp, 10))
	q.Set("sig", httpserver.SignPath(secret, u.Path, exp))
	u.RawQuery = q.Encode()
	return u.String()
}
