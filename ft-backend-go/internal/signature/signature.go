// Package signature provides the FC-Sign HMAC-MD5 request-signing middleware.
//
// 修复 PROJECT_REVIEW.md 问题4: 密钥硬编码并提交到了仓库。
// 旧代码 secret-key: "6haggb2ys1o216q7nojsptkzn1sasjtu" 写死在 application.yml 并提交。
// 本实现：secret 只从环境变量 SIGN_SECRET 读取，绝不硬编码，绝不入仓库。
//
// 注意：旧版客户端曾把密钥硬编码进 APP，新方案密钥不应出现在客户端。
// 客户端改为向服务端换取短期签名，或由后端代签。
//
// 签名算法：hex(hmac_md5(secret, body))
package signature

import (
	"crypto/hmac"
	"crypto/md5"
	"encoding/hex"
	"io"
)

// Compute returns hex(hmac_md5(secret, body)).
// This is the canonical FC-Sign value the client must send in the FC-Sign header.
func Compute(secret string, body []byte) string {
	mac := hmac.New(md5.New, []byte(secret))
	mac.Write(body)
	return hex.EncodeToString(mac.Sum(nil))
}

// Verify returns true if clientSign equals hex(hmac_md5(secret, body)).
// Uses constant-time comparison to prevent timing attacks.
func Verify(secret string, body []byte, clientSign string) bool {
	expected := Compute(secret, body)
	return hmac.Equal([]byte(expected), []byte(clientSign))
}

// VerifyReader reads the body from r and verifies the signature, returning the
// body bytes (so callers can restore the body for downstream handlers).
func VerifyReader(secret string, r io.Reader, clientSign string) (bool, []byte, error) {
	body, err := io.ReadAll(r)
	if err != nil {
		return false, nil, err
	}
	return Verify(secret, body, clientSign), body, nil
}
