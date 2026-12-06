// Package configapp parses all environment configuration for the application.
// 修复 PROJECT_REVIEW.md 问题4: 所有敏感项只从环境变量读取，绝不入仓库。
package configapp

import (
	"fmt"
	"strings"
	"time"

	"github.com/caarlos0/env/v10"
)

// Config is the top-level application configuration parsed from env vars.
type Config struct {
	// Server
	HTTPAddr           string `env:"HTTP_ADDR" envDefault:":8080"`
	AppEnv             string `env:"APP_ENV" envDefault:"dev"`
	CORSAllowedOrigins string `env:"CORS_ALLOWED_ORIGINS" envDefault:""`
	TrustProxy         bool   `env:"TRUST_PROXY" envDefault:"false"`
	// AuthRateLimit caps public write requests per IP+path per minute; 0 disables.
	AuthRateLimit int `env:"AUTH_RATE_LIMIT_PER_MINUTE" envDefault:"60"`
	// Per-account password-login lockout.
	LoginMaxAttempts int           `env:"LOGIN_MAX_ATTEMPTS" envDefault:"10"`
	LoginWindow      time.Duration `env:"LOGIN_WINDOW" envDefault:"15m"`

	// JWT (问题4: 绝不硬编码)
	JWTSecret     string        `env:"JWT_SECRET" envDefault:""`
	JWTAccessTTL  time.Duration `env:"JWT_ACCESS_TTL" envDefault:"2h"`
	JWTRefreshTTL time.Duration `env:"JWT_REFRESH_TTL" envDefault:"720h"`

	// FC-Sign (问题4: 绝不硬编码). SignSecretPrevious enables a rotation window.
	SignSecret         string `env:"SIGN_SECRET" envDefault:""`
	SignSecretPrevious string `env:"SIGN_SECRET_PREVIOUS" envDefault:""`

	// DB / Redis
	DBDSN      string `env:"DB_DSN" envDefault:"postgres://furtrax:furtrax@localhost:5432/furtrax?sslmode=disable"`
	DBMaxConns int32  `env:"DB_MAX_CONNS" envDefault:"20"`
	RedisURL   string `env:"REDIS_URL" envDefault:"redis://localhost:6379/0"`

	// Aliyun SMS
	AliyunSMSAccessKeyID     string `env:"ALIYUN_SMS_ACCESS_KEY_ID" envDefault:""`
	AliyunSMSAccessKeySecret string `env:"ALIYUN_SMS_ACCESS_KEY_SECRET" envDefault:""`
	AliyunSMSSignName        string `env:"ALIYUN_SMS_SIGN_NAME" envDefault:""`
	AliyunSMSTemplateCode    string `env:"ALIYUN_SMS_TEMPLATE_CODE" envDefault:""`

	// FCM
	FCMServiceAccountFile string `env:"FCM_SERVICE_ACCOUNT_FILE" envDefault:""`

	// Facebook (问题3: 校验 token 取 sub)
	FBAppID     string `env:"FB_APP_ID" envDefault:""`
	FBAppSecret string `env:"FB_APP_SECRET" envDefault:""`

	// Google (问题3: 校验 token 取 sub)
	GoogleClientID string `env:"GOOGLE_CLIENT_ID" envDefault:""`

	// Upload
	UploadDir          string        `env:"UPLOAD_DIR" envDefault:"./uploads"`
	UploadBaseURL      string        `env:"UPLOAD_BASE_URL" envDefault:""`
	UploadURLSecret    string        `env:"UPLOAD_URL_SECRET" envDefault:""`
	UploadURLTTL       time.Duration `env:"UPLOAD_URL_TTL" envDefault:"0"`
	UploadLegacyPublic bool          `env:"UPLOAD_LEGACY_PUBLIC" envDefault:"true"`

	// Tag info redirect (L1: GET /v1/sn/{tag_id} → 302 to <TagInfoBaseURL>/tag/info.html?tag_id=...)
	TagInfoBaseURL string `env:"TAG_INFO_BASE_URL" envDefault:"https://followcat.me"`

	// Logging
	LogLevel  string `env:"LOG_LEVEL" envDefault:"info"`
	LogFormat string `env:"LOG_FORMAT" envDefault:"json"`
}

// Load parses environment variables into a Config.
func Load() (*Config, error) {
	cfg := &Config{}
	if err := env.Parse(cfg); err != nil {
		return nil, fmt.Errorf("parse env: %w", err)
	}
	if err := cfg.Validate(); err != nil {
		return nil, err
	}
	return cfg, nil
}

// Validate enforces that required secrets are present (non-empty) at startup.
// 修复问题4: 密钥绝不入仓库；启动时校验防止使用默认空值.
func (c *Config) Validate() error {
	var missing []string
	if c.JWTSecret == "" {
		missing = append(missing, "JWT_SECRET")
	}
	if len(c.JWTSecret) < 32 {
		missing = append(missing, "JWT_SECRET (must be >= 32 bytes)")
	}
	if c.SignSecret == "" {
		missing = append(missing, "SIGN_SECRET")
	}
	if c.DBDSN == "" {
		missing = append(missing, "DB_DSN")
	}
	if len(missing) > 0 {
		return fmt.Errorf("missing required env vars: %s", strings.Join(missing, ", "))
	}
	return nil
}

// CORSOrigins splits CORSAllowedOrigins into a slice.
func (c *Config) CORSOrigins() []string {
	if c.CORSAllowedOrigins == "" {
		return nil
	}
	parts := strings.Split(c.CORSAllowedOrigins, ",")
	out := make([]string, 0, len(parts))
	for _, p := range parts {
		if s := strings.TrimSpace(p); s != "" {
			out = append(out, s)
		}
	}
	return out
}
