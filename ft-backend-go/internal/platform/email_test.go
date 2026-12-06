package platform

import (
	"context"
	"log/slog"
	"testing"
)

func TestStubEmailRefusesWhenLoggingIsDisabled(t *testing.T) {
	s := NewStubEmailSender(slog.Default(), false)
	if err := s.Send(context.Background(), "user@example.com", "123456"); err == nil {
		t.Fatal("production stub must refuse instead of silently accepting")
	}
}

func TestStubEmailAcceptsInDevelopment(t *testing.T) {
	s := NewStubEmailSender(slog.Default(), true)
	if err := s.Send(context.Background(), "user@example.com", "123456"); err != nil {
		t.Fatalf("development stub should accept: %v", err)
	}
}
