package httpserver

import (
	"context"
	"crypto/hmac"
	"crypto/md5"
	"encoding/hex"
	"errors"
	"net/http"
	"runtime/debug"
	"strings"
	"time"

	"github.com/go-chi/chi/v5/middleware"
	"log/slog"
)

// ctxKey is unexported to avoid key collisions.
type ctxKey int

const (
	ctxKeyUserID ctxKey = iota
	ctxKeyRequestID
)

// UserIDFromContext returns the authenticated user ID from ctx, or "" if absent.
// 修复 PROJECT_REVIEW.md 问题1: 绝不硬编码返回 1L。
// Handlers MUST use this to obtain the real authenticated userID instead of
// the legacy extractUserIdFromToken that always returned 1.
func UserIDFromContext(ctx context.Context) string {
	if v, ok := ctx.Value(ctxKeyUserID).(string); ok {
		return v
	}
	return ""
}

// SetUserID injects the authenticated userID into ctx (used by AuthMiddleware).
func SetUserID(ctx context.Context, userID string) context.Context {
	return context.WithValue(ctx, ctxKeyUserID, userID)
}

// ----------------------------------------------------------------------------
// AuthMiddleware
// 修复 PROJECT_REVIEW.md 问题1: 越权访问漏洞。
// 旧代码 extractUserIdFromToken 硬编码 return 1L，导致任何登录用户都被当成 ID=1，
// 可越权修改/删除他人资源。本中间件解析 JWT → 注入真实 userID 到 ctx。
// Handlers 用 UserIDFromContext(ctx) 取真实 userID。
// ----------------------------------------------------------------------------
// tokenVerifier is a small interface so middleware doesn't import internal/auth
// directly (avoids import cycles). The auth package supplies an adapter.
type TokenVerifier interface {
	// VerifyAccessToken returns the userID encoded in the JWT, or an error.
	VerifyAccessToken(ctx context.Context, token string) (userID string, err error)
}

// AuthMiddleware enforces a valid Bearer JWT on protected routes.
func AuthMiddleware(verifier TokenVerifier, logger *slog.Logger) func(http.Handler) http.Handler {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			authHeader := r.Header.Get("Authorization")
			if !strings.HasPrefix(authHeader, "Bearer ") {
				RespondError(w, r, logger, ErrUnauthorized)
				return
			}
			token := strings.TrimPrefix(authHeader, "Bearer ")
			userID, err := verifier.VerifyAccessToken(r.Context(), token)
			if err != nil {
				RespondError(w, r, logger, ErrUnauthorized)
				return
			}
			// 注入真实 userID（不再是硬编码 1）
			ctx := SetUserID(r.Context(), userID)
			next.ServeHTTP(w, r.WithContext(ctx))
		})
	}
}

// ----------------------------------------------------------------------------
// SignMiddleware
// 保留 FC-Sign 机制：hex(hmac_md5(secret, body)) 校验。
// 修复 PROJECT_REVIEW.md 问题4: secret 从环境变量读取，绝不硬编码。
// 旧版客户端曾把密钥硬编码进 APP，新方案密钥不应出现在客户端；
// 客户端改为向服务端换取短期签名，或由后端代签。
// ----------------------------------------------------------------------------
func SignMiddleware(secret string, logger *slog.Logger) func(http.Handler) http.Handler {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			// Only verify signature for write methods (POST/PUT/DELETE/PATCH).
			if r.Method == http.MethodGet || r.Method == http.MethodHead {
				next.ServeHTTP(w, r)
				return
			}
			if secret == "" {
				RespondError(w, r, logger, NewAppError(
					http.StatusInternalServerError, "SIGN_SECRET_MISSING",
					"server misconfiguration", nil))
				return
			}
			clientSign := r.Header.Get("FC-Sign")
			if clientSign == "" {
				RespondError(w, r, logger, NewAppError(
					http.StatusUnauthorized, "SIGN_MISSING",
					"missing FC-Sign header", nil))
				return
			}
			// Read body for signing, then restore it for downstream handlers.
			body, err := readAndRestoreBody(r)
			if err != nil {
				if errors.Is(err, ErrPayloadTooLarge) {
					RespondError(w, r, logger, ErrPayloadTooLarge)
				} else {
					RespondError(w, r, logger, NewAppError(
						http.StatusBadRequest, "SIGN_BODY", "cannot read request body", err))
				}
				return
			}
			mac := hmac.New(md5.New, []byte(secret))
			mac.Write(body)
			expected := hex.EncodeToString(mac.Sum(nil))
			if !hmac.Equal([]byte(clientSign), []byte(expected)) {
				RespondError(w, r, logger, NewAppError(
					http.StatusUnauthorized, "SIGN_INVALID",
					"invalid signature", nil))
				return
			}
			next.ServeHTTP(w, r)
		})
	}
}

// ----------------------------------------------------------------------------
// RecoverMiddleware catches panics and returns 500 (no stack to client).
// 修复问题19: 不把异常 message 直接抛给客户端。
// ----------------------------------------------------------------------------
func RecoverMiddleware(logger *slog.Logger) func(http.Handler) http.Handler {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			defer func() {
				if rec := recover(); rec != nil {
					logger.Error("panic recovered",
						slog.Any("panic", rec),
						slog.String("stack", string(debug.Stack())),
					)
					RespondError(w, r, logger, ErrInternal)
				}
			}()
			next.ServeHTTP(w, r)
		})
	}
}

// RequestIDMiddleware injects a request ID (uses chi/middleware.RequestID).
func RequestIDMiddleware() func(http.Handler) http.Handler {
	return middleware.RequestID
}

// LoggerMiddleware logs each request via slog.
func LoggerMiddleware(logger *slog.Logger) func(http.Handler) http.Handler {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			start := time.Now()
			ww := middleware.NewWrapResponseWriter(w, r.ProtoMajor)
			next.ServeHTTP(ww, r)
			logger.Info("http request",
				slog.String("request_id", middleware.GetReqID(r.Context())),
				slog.String("method", r.Method),
				slog.String("path", r.URL.Path),
				slog.Int("status", ww.Status()),
				slog.Int("bytes", ww.BytesWritten()),
				slog.Duration("duration", time.Since(start)),
			)
		})
	}
}

// CORSMiddleware allows browser clients from an explicit origin allowlist.
// An empty allowlist disables cross-origin access (the safe default).
func CORSMiddleware(allowed []string) func(http.Handler) http.Handler {
	allow := make(map[string]struct{}, len(allowed))
	for _, o := range allowed {
		allow[o] = struct{}{}
	}
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			origin := r.Header.Get("Origin")
			if _, ok := allow[origin]; ok {
				w.Header().Set("Access-Control-Allow-Origin", origin)
				w.Header().Set("Vary", "Origin")
				w.Header().Set("Access-Control-Allow-Methods", "GET,POST,PUT,DELETE,PATCH,OPTIONS")
				w.Header().Set("Access-Control-Allow-Headers", "Authorization,Content-Type,FC-Sign,X-Request-ID")
				w.Header().Set("Access-Control-Allow-Credentials", "true")
			}
			if r.Method == http.MethodOptions {
				w.WriteHeader(http.StatusNoContent)
				return
			}
			next.ServeHTTP(w, r)
		})
	}
}

// reqIDFrom returns the chi request id (empty if RequestIDMiddleware is absent).
func reqIDFrom(r *http.Request) string {
	return middleware.GetReqID(r.Context())
}
