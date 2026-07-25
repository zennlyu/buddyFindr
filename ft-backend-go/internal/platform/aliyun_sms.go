package platform

import (
	"context"
	"errors"
)

// StubAliyunSMS is a no-op SMS sender used until the Aliyun SDK is wired.
// In production, replace with an adapter over github.com/aliyun/alibaba-cloud-sdk-go.
type StubAliyunSMS struct {
	AccessKeyID     string
	AccessKeySecret string
	SignName        string
	TemplateCode    string
}

// NewStubAliyunSMS constructs the stub sender from env-provided config.
func NewStubAliyunSMS(accessKeyID, accessKeySecret, signName, templateCode string) *StubAliyunSMS {
	return &StubAliyunSMS{
		AccessKeyID:     accessKeyID,
		AccessKeySecret: accessKeySecret,
		SignName:        signName,
		TemplateCode:    templateCode,
	}
}

// Send logs the code (stub). Real impl calls Aliyun SendSms API.
func (s *StubAliyunSMS) Send(ctx context.Context, fullPhone, code string) error {
	_ = ctx
	if s.AccessKeyID == "" || s.AccessKeySecret == "" {
		return errors.New("aliyun sms credentials not configured")
	}
	// TODO: integrate Aliyun SDK: SendSms(fullPhone, signName, templateCode, `{"code":"..."}`).
	_ = fullPhone
	_ = code
	return nil
}
