package platform

import (
	"context"
	"errors"
	"log/slog"
)

// StubEmailSender is a no-op email vcode sender used until the SMTP/3rd-party
// mailer is wired. In production, replace with an adapter over an SMTP client
// or a transactional email provider (e.g. Aliyun DirectMail, SES).
type StubEmailSender struct {
	logger *slog.Logger
	// allowLog is true only outside production: logging a verification code is
	// a credential leak. In production the stub refuses instead.
	allowLog bool
}

// NewStubEmailSender constructs the stub email sender. allowLog must be false
// in production.
func NewStubEmailSender(logger *slog.Logger, allowLog bool) *StubEmailSender {
	return &StubEmailSender{logger: logger, allowLog: allowLog}
}

// Send logs the code at info level (stub). Real impl calls the mailer API.
func (s *StubEmailSender) Send(ctx context.Context, to, code string) error {
	_ = ctx
	if s == nil || !s.allowLog {
		return errors.New("email sender not configured")
	}
	if s.logger != nil {
		s.logger.Info("email vcode (stub)",
			slog.String("to", to),
			slog.String("code", code),
		)
	}
	return nil
}
