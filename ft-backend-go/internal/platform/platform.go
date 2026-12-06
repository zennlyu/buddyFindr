// Package platform wraps external platform clients (Aliyun SMS, email, social
// token verification) so business modules depend on interfaces rather than
// concrete SDKs. It must not import any domain package.
//
// 修复 PROJECT_REVIEW.md 问题4: 所有密钥通过环境变量注入，封装在此处，不外泄。
package platform

import (
	"context"
)

// AliyunSMSClient is the interface for sending SMS via Aliyun.
// Implemented by an adapter over the Aliyun SDK; the skeleton provides a
// stub so the code compiles without the SDK at skeleton stage.
type AliyunSMSClient interface {
	Send(ctx context.Context, fullPhone, code string) error
}
