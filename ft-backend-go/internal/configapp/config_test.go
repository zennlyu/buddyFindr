package configapp

import (
	"os"
	"strings"
	"testing"
	"time"
)

func TestValidateRequiresSecrets(t *testing.T) {
	cases := []struct {
		name string
		cfg  Config
		want string
	}{
		{"short jwt", Config{JWTSecret: "short", SignSecret: "s"}, "JWT_SECRET (must be >= 32 bytes)"},
		{"missing sign", Config{JWTSecret: strings.Repeat("a", 32)}, "SIGN_SECRET"},
		{"missing db", Config{JWTSecret: strings.Repeat("a", 32), SignSecret: "s", DBDSN: ""}, "DB_DSN"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			err := tc.cfg.Validate()
			if err == nil || !strings.Contains(err.Error(), tc.want) {
				t.Fatalf("Validate() = %v, want error containing %q", err, tc.want)
			}
		})
	}

	ok := Config{JWTSecret: strings.Repeat("a", 32), SignSecret: "s", DBDSN: "postgres://x"}
	if err := ok.Validate(); err != nil {
		t.Fatalf("valid config rejected: %v", err)
	}
}

func TestCORSOrigins(t *testing.T) {
	cfg := Config{CORSAllowedOrigins: " https://a.example ,, https://b.example "}
	got := cfg.CORSOrigins()
	want := []string{"https://a.example", "https://b.example"}
	if len(got) != len(want) || got[0] != want[0] || got[1] != want[1] {
		t.Fatalf("CORSOrigins() = %#v, want %#v", got, want)
	}
	empty := Config{}
	if empty.CORSOrigins() != nil {
		t.Fatal("empty CORS settings must return nil")
	}
}

func TestLoadAppliesDefaults(t *testing.T) {
	t.Setenv("JWT_SECRET", strings.Repeat("a", 32))
	t.Setenv("SIGN_SECRET", "sign")
	unset := []string{
		"TRUST_PROXY", "AUTH_RATE_LIMIT_PER_MINUTE", "LOGIN_MAX_ATTEMPTS",
		"LOGIN_WINDOW", "JWT_ACCESS_TTL", "JWT_REFRESH_TTL", "HTTP_ADDR",
		"CORS_ALLOWED_ORIGINS", "UPLOAD_DIR", "LOG_LEVEL", "LOG_FORMAT",
	}
	for _, key := range unset {
		old, had := os.LookupEnv(key)
		if err := os.Unsetenv(key); err != nil {
			t.Fatal(err)
		}
		t.Cleanup(func() {
			if had {
				_ = os.Setenv(key, old)
			}
		})
	}

	cfg, err := Load()
	if err != nil {
		t.Fatalf("Load() error: %v", err)
	}
	if cfg.HTTPAddr != ":8080" || cfg.TrustProxy || cfg.AuthRateLimit != 60 {
		t.Fatalf("unexpected server defaults: %+v", cfg)
	}
	if cfg.LoginMaxAttempts != 10 || cfg.LoginWindow != 15*time.Minute {
		t.Fatalf("unexpected login policy defaults: %+v", cfg)
	}
	if cfg.JWTAccessTTL != 2*time.Hour || cfg.JWTRefreshTTL != 720*time.Hour {
		t.Fatalf("unexpected JWT TTL defaults: %+v", cfg)
	}
	if cfg.UploadDir != "./uploads" || cfg.LogLevel != "info" {
		t.Fatalf("unexpected upload/log defaults: %+v", cfg)
	}
}

func TestLoadRejectsInvalidDuration(t *testing.T) {
	t.Setenv("JWT_SECRET", strings.Repeat("a", 32))
	t.Setenv("SIGN_SECRET", "sign")
	t.Setenv("LOGIN_WINDOW", "not-a-duration")
	if _, err := Load(); err == nil {
		t.Fatal("Load() must reject an invalid LOGIN_WINDOW")
	}
}
