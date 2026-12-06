package httpserver

import (
	"crypto/hmac"
	"crypto/sha256"
	"encoding/hex"
	"strconv"
	"strings"
	"time"
)

// SignPath returns hex(HMAC-SHA256(secret, path+"\n"+exp)).
func SignPath(secret, path string, exp int64) string {
	mac := hmac.New(sha256.New, []byte(secret))
	mac.Write([]byte(path))
	mac.Write([]byte("\n"))
	mac.Write([]byte(strconv.FormatInt(exp, 10)))
	return hex.EncodeToString(mac.Sum(nil))
}

// VerifySignedPath checks exp and sig for a public upload path. Empty secret or
// non-positive exp always fails closed.
func VerifySignedPath(secret, path, expStr, sig string) bool {
	if secret == "" || sig == "" {
		return false
	}
	exp, err := strconv.ParseInt(expStr, 10, 64)
	if err != nil || exp < 0 {
		return false
	}
	if exp > 0 && time.Now().Unix() > exp {
		return false
	}
	expected := SignPath(secret, path, exp)
	return hmac.Equal([]byte(strings.ToLower(sig)), []byte(expected))
}
