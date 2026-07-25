// Package platform wraps external platform clients (Aliyun SMS, FCM, Facebook,
// Google) so business modules depend on interfaces rather than concrete SDKs.
//
// 修复 PROJECT_REVIEW.md 问题4: 所有密钥通过环境变量注入，封装在此处，不外泄。
package platform

import (
	"context"

	"github.com/FurTrax/ft-backend-go/internal/notify"
)

// AliyunSMSClient is the interface for sending SMS via Aliyun.
// Implemented by an adapter over the Aliyun SDK; the skeleton provides a
// stub so the code compiles without the SDK at skeleton stage.
type AliyunSMSClient interface {
	Send(ctx context.Context, fullPhone, code string) error
}

// FCMClientAdapter adapts a Firebase FCM client to notify.FCMClient.
type FCMClientAdapter struct {
	// In production this wraps firebase.google.com/go/messaging.Client.
}

// NewFCMClientAdapter constructs an FCM adapter. Credentials are loaded from
// the service-account file path in env (FCM_SERVICE_ACCOUNT_FILE).
func NewFCMClientAdapter(_ string) *FCMClientAdapter {
	return &FCMClientAdapter{}
}

// Send implements notify.FCMClient. TODO: integrate firebase messaging SDK.
func (a *FCMClientAdapter) Send(ctx context.Context, fcmToken string, msg notify.PushMessage) error {
	// Skeleton stub; real implementation calls the FCM HTTP v1 API.
	_ = ctx
	_ = fcmToken
	_ = msg
	return nil
}

// Compile-time interface checks.
var (
	_ notify.FCMClient = (*FCMClientAdapter)(nil)
)
