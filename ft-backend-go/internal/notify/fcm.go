package notify

import "context"

// FCMClientAdapter adapts a Firebase Cloud Messaging client to FCMClient.
// It lives in the notify domain because it implements notify.FCMClient; the
// generic platform package must not depend on a domain.
type FCMClientAdapter struct {
	// In production this wraps firebase.google.com/go/messaging.Client.
}

// NewFCMClientAdapter constructs an FCM adapter. Credentials are loaded from
// the service-account file path in env (FCM_SERVICE_ACCOUNT_FILE).
func NewFCMClientAdapter(_ string) *FCMClientAdapter {
	return &FCMClientAdapter{}
}

// Send implements FCMClient. TODO: integrate the Firebase messaging SDK.
func (a *FCMClientAdapter) Send(ctx context.Context, fcmToken string, msg PushMessage) error {
	// Skeleton stub; real implementation calls the FCM HTTP v1 API.
	_ = ctx
	_ = fcmToken
	_ = msg
	return nil
}

// Compile-time interface check.
var _ FCMClient = (*FCMClientAdapter)(nil)
