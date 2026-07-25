// Package main is the API server entry point.
// It assembles dependencies, starts the HTTP server, and performs graceful
// shutdown on SIGINT/SIGTERM.
package main

import (
	"context"
	"errors"
	"net/http"
	"os/signal"
	"syscall"
	"time"

	"github.com/go-chi/chi/v5"
	"log/slog"

	"github.com/FurTrax/ft-backend-go/internal/auth"
	"github.com/FurTrax/ft-backend-go/internal/avatar"
	"github.com/FurTrax/ft-backend-go/internal/breed"
	"github.com/FurTrax/ft-backend-go/internal/chat"
	configmod "github.com/FurTrax/ft-backend-go/internal/config"
	"github.com/FurTrax/ft-backend-go/internal/configapp"
	"github.com/FurTrax/ft-backend-go/internal/device"
	"github.com/FurTrax/ft-backend-go/internal/lostpet"
	"github.com/FurTrax/ft-backend-go/internal/notify"
	"github.com/FurTrax/ft-backend-go/internal/pet"
	"github.com/FurTrax/ft-backend-go/internal/platform"
	"github.com/FurTrax/ft-backend-go/internal/sms"
	"github.com/FurTrax/ft-backend-go/internal/sn"
	"github.com/FurTrax/ft-backend-go/internal/social"
	"github.com/FurTrax/ft-backend-go/internal/upload"
	"github.com/FurTrax/ft-backend-go/internal/user"
	"github.com/FurTrax/ft-backend-go/internal/zone"
	"github.com/FurTrax/ft-backend-go/pkg/httpserver"
	"github.com/FurTrax/ft-backend-go/pkg/observability"
	"github.com/FurTrax/ft-backend-go/pkg/postgres"
	"github.com/FurTrax/ft-backend-go/pkg/ratelimit"
	"github.com/FurTrax/ft-backend-go/pkg/redisx"
	"github.com/FurTrax/ft-backend-go/pkg/ws"
)

func main() {
	// 1) Load config from env (问题4: secrets only from env).
	cfg, err := configapp.Load()
	if err != nil {
		panic(err)
	}

	// 2) Logger.
	logger := observability.New(observability.Config{Level: cfg.LogLevel, Format: cfg.LogFormat})

	// 3) Infrastructure: Postgres pool + Redis client.
	rootCtx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()

	pool, err := postgres.NewPool(rootCtx, postgres.Config{DSN: cfg.DBDSN, MaxConns: cfg.DBMaxConns}, logger)
	if err != nil {
		logger.Error("failed to init postgres", slog.Any("err", err))
		panic(err)
	}
	defer pool.Close()

	rdb, err := redisx.New(rootCtx, redisx.Config{URL: cfg.RedisURL}, logger)
	if err != nil {
		logger.Error("failed to init redis", slog.Any("err", err))
		panic(err)
	}
	defer rdb.Close()

	// 4) Rate limiter (问题6: Redis token bucket).
	limiter := ratelimit.New(rdb)

	// 5) JWT manager + auth service (问题1: userID from JWT, never hardcoded).
	jwtMgr := auth.NewJWTManager(auth.JWTConfig{
		Secret:     cfg.JWTSecret,
		AccessTTL:  cfg.JWTAccessTTL,
		RefreshTTL: cfg.JWTRefreshTTL,
		Issuer:     "furtrax",
	})

	// VCode store + SMS service (问题6: rate-limited vcode).
	codeStore := sms.NewRedisCodeStore(rdb)
	aliyunSMS := platform.NewStubAliyunSMS(
		cfg.AliyunSMSAccessKeyID, cfg.AliyunSMSAccessKeySecret,
		cfg.AliyunSMSSignName, cfg.AliyunSMSTemplateCode,
	)
	emailSender := platform.NewStubEmailSender(logger)
	smsLimits := sms.RateLimits{
		PerTargetCooldown: 60 * time.Second,
		PerTargetDaily:    10,
		PerIPDaily:        100,
	}
	// smsSvc dispatches to SMS for phone targets and Email for email targets
	// (问题6: rate-limited vcode, 6-digit code, 5min TTL).
	smsSvc := sms.NewServiceWithEmail(aliyunSMS, emailSender, codeStore, limiter, smsLimits, logger)

	// Auth service wired with real pgx-backed repo + SMS code store as
	// VCodeChecker. 修复问题1: userID only from JWT; 修复问题3: thirdparty sub.
	authRepo := auth.NewRepository(pool)
	authSvc := auth.NewService(authRepo, jwtMgr, smsSvc, cfg.FBAppID, cfg.FBAppSecret, cfg.GoogleClientID)

	// 6) WS hubs (问题5、20: token via header, Map[userID]Set[conn], offline msgs).
	chatHub := ws.NewHub(logger, 30*time.Second, nil)
	notifyHub := ws.NewHub(logger, 30*time.Second, nil)

	// Inject ctx→userID readers for chat/notify handlers.
	chat.SetUserIDFunc(func(ctx context.Context) string {
		return httpserver.UserIDFromContext(ctx)
	})
	notify.SetUserIDFunc(func(r *http.Request) string {
		return httpserver.UserIDFromContext(r.Context())
	})

	// 7) Domain services. L1-L2 modules use real pgx-backed repos; the
	// remaining domains keep noop repos until their L3-L8 work lands.
	userRepo := user.NewRepository(pool)
	userSvc := user.NewServiceWithVCode(userRepo, smsSvc)
	// L3-L4: real pgx-backed pet + lostpet repos; pet service verifies
	// ownership of a pet before a lost record is published for it (问题1).
	petSvc := pet.NewService(pet.NewRepository(pool))
	lostpetSvc := lostpet.NewServiceWithPetVerifier(lostpet.NewRepository(pool), petVerifierAdapter{svc: petSvc})
	deviceSvc := device.NewService(device.NewRepository(pool))
	// L5-L7: real pgx-backed social repo (Follow/Unfollow/Block/Unblock/List*).
	socialSvc := social.NewService(social.NewRepository(pool))
	configSvc := configmod.NewService(configmod.NewRepository(pool))
	uploadSvc := upload.NewService(
		upload.NewLocalDiskStorage(cfg.UploadDir, logger),
		upload.Config{UploadDir: cfg.UploadDir, BaseURL: cfg.UploadBaseURL},
	)

	// Chat/notify services (real pgx-backed repos; 修复问题20: offline msgs).
	chatSvc := chat.NewService(chat.NewRepository(pool), chatHubAdapter{chatHub})
	notifySvc := notify.NewService(notify.NewRepository(pool), platform.NewFCMClientAdapter(cfg.FCMServiceAccountFile), notifyHubAdapter{notifyHub})

	// 8) Build handlers.
	authHandler := auth.NewHandler(authSvc, logger)
	userHandler := user.NewHandler(userSvc, logger)
	petHandler := pet.NewHandler(petSvc, logger)
	lostpetHandler := lostpet.NewHandler(lostpetSvc, logger)
	deviceHandler := device.NewHandler(deviceSvc, logger)
	socialHandler := social.NewHandler(socialSvc, logger)
	chatHandler := chat.NewHandler(chatSvc, logger)
	notifyHandler := notify.NewHandler(notifySvc, logger)
	uploadHandler := upload.NewHandler(uploadSvc, logger)
	smsHandler := sms.NewHandler(smsSvc, logger)
	configHandler := configmod.NewHandler(configSvc, logger)
	// L1 stateless read handlers (public).
	zoneHandler := zone.NewHandler(zone.NewRepository(pool), logger)
	breedHandler := breed.NewHandler(breed.NewRepository(pool), logger)
	avatarHandler := avatar.NewHandler(avatar.NewRepository(pool), logger)
	snHandler := sn.NewHandler(cfg.TagInfoBaseURL, logger)

	// 9) Router with middleware chain.
	// 修复: 公开路由 (login/register/vcode/sms/zones/breeds/avatars/sn) 不能
	// 经过 AuthMiddleware，否则未登录用户无法访问。签名校验只对写方法生效。
	r := chi.NewRouter()
	r.Use(httpserver.RequestIDMiddleware())
	r.Use(httpserver.RecoverMiddleware(logger))
	r.Use(httpserver.LoggerMiddleware(logger))

	// Public routes — signature verification applies to writes; no auth.
	r.Group(func(r chi.Router) {
		r.Use(httpserver.SignMiddleware(cfg.SignSecret, logger))
		authHandler.Register(r) // check_email/check_user/register/login/refresh/reset_user_pwd
		smsHandler.Mount(r)     // sms/send + vcode/*
	})
	// Public GET routes — no FC-Sign, no auth (L1 stateless reads + sn redirect).
	zoneHandler.Mount(r)
	breedHandler.Mount(r)
	avatarHandler.Mount(r)
	snHandler.Mount(r)

	// Authenticated routes — require a valid Bearer access_token.
	// 修复问题1: AuthMiddleware injects the real userID into ctx.
	r.Group(func(r chi.Router) {
		r.Use(httpserver.SignMiddleware(cfg.SignSecret, logger))
		r.Use(httpserver.AuthMiddleware(authVerifierAdapter{svc: authSvc}, logger))
		userHandler.Mount(r)
		petHandler.Mount(r)
		lostpetHandler.Mount(r)
		deviceHandler.Mount(r)
		socialHandler.Mount(r)
		chatHandler.Mount(r)
		notifyHandler.Mount(r)
		uploadHandler.Mount(r)
		configHandler.Mount(r)
	})

	// Health check (unauthenticated).
	r.Get("/healthz", func(w http.ResponseWriter, r *http.Request) {
		httpserver.RespondOK(w, map[string]string{"status": "ok"})
	})

	// Static asset server for uploaded files. Maps /uploads/* → cfg.UploadDir
	// on disk so the relative web paths returned by the upload endpoints
	// (e.g. /uploads/avt/<userid>/<uuid>.jpg) are directly fetchable.
	// 修复问题10: relative web path is now resolvable via this handler.
	r.Handle("/uploads/*", http.StripPrefix("/uploads/", http.FileServer(http.Dir(cfg.UploadDir))))

	srv := &http.Server{
		Addr:              cfg.HTTPAddr,
		Handler:           r,
		ReadHeaderTimeout: 10 * time.Second,
		ReadTimeout:       30 * time.Second,
		WriteTimeout:      30 * time.Second,
		IdleTimeout:       120 * time.Second,
	}

	// 10) Graceful shutdown on SIGINT/SIGTERM.
	ctx, stop := signal.NotifyContext(context.Background(), syscall.SIGINT, syscall.SIGTERM)
	defer stop()

	errCh := make(chan error, 1)
	go func() {
		logger.Info("http server starting", slog.String("addr", srv.Addr))
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			errCh <- err
		}
	}()

	select {
	case err := <-errCh:
		logger.Error("server failed", slog.Any("err", err))
	case <-ctx.Done():
		logger.Info("shutdown signal received, draining...")
		shutCtx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
		defer cancel()
		if err := srv.Shutdown(shutCtx); err != nil {
			logger.Error("graceful shutdown failed", slog.Any("err", err))
		}
		logger.Info("http server stopped")
	}
}

// authVerifierAdapter adapts auth.Service to httpserver.TokenVerifier.
// 修复问题1: middleware 调用此 adapter 取真实 userID 注入 ctx.
type authVerifierAdapter struct {
	svc auth.Service
}

func (a authVerifierAdapter) VerifyAccessToken(ctx context.Context, token string) (string, error) {
	return a.svc.VerifyAccessToken(ctx, token)
}

// petVerifierAdapter adapts pet.Service to lostpet.PetVerifier so the lost-pet
// module can confirm a pet belongs to the caller before publishing (问题1).
type petVerifierAdapter struct {
	svc pet.Service
}

func (a petVerifierAdapter) VerifyOwnership(ctx context.Context, userID, petID int64) error {
	return a.svc.VerifyOwnership(ctx, userID, petID)
}

// chatHubAdapter adapts pkg/ws.Hub to the chat.Hub interface.
type chatHubAdapter struct{ h *ws.Hub }

func (a chatHubAdapter) SendToUser(ctx context.Context, userID string, data []byte) int {
	return a.h.SendToUser(ctx, userID, data)
}
func (a chatHubAdapter) Register(userID string, c chat.Conn) bool {
	return a.h.Register(userID, chatConnAdapter{c})
}
func (a chatHubAdapter) Unregister(userID string, c chat.Conn) {
	a.h.Unregister(userID, chatConnAdapter{c})
}

type chatConnAdapter struct{ c chat.Conn }

func (a chatConnAdapter) Send(ctx context.Context, data []byte) error {
	return a.c.Send(ctx, data)
}
func (a chatConnAdapter) Close(code int, reason string) error {
	return a.c.Close(code, reason)
}

// notifyHubAdapter adapts pkg/ws.Hub to notify.Hub.
type notifyHubAdapter struct{ h *ws.Hub }

func (a notifyHubAdapter) SendToUser(ctx context.Context, userID string, data []byte) int {
	return a.h.SendToUser(ctx, userID, data)
}
func (a notifyHubAdapter) Register(userID string, c notify.Conn) bool {
	return a.h.Register(userID, notifyConnAdapter{c})
}
func (a notifyHubAdapter) Unregister(userID string, c notify.Conn) {
	a.h.Unregister(userID, notifyConnAdapter{c})
}

type notifyConnAdapter struct{ c notify.Conn }

func (a notifyConnAdapter) Send(ctx context.Context, data []byte) error {
	return a.c.Send(ctx, data)
}
func (a notifyConnAdapter) Close(code int, reason string) error {
	return a.c.Close(code, reason)
}
