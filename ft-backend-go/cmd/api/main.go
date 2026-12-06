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

	"log/slog"

	"github.com/FurTrax/ft-backend-go/internal/app"
	"github.com/FurTrax/ft-backend-go/internal/auth"
	"github.com/FurTrax/ft-backend-go/internal/avatar"
	"github.com/FurTrax/ft-backend-go/internal/breed"
	"github.com/FurTrax/ft-backend-go/internal/chat"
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
	"github.com/FurTrax/ft-backend-go/internal/userconfig"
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
	isProd := cfg.AppEnv == "prod"
	emailSender := platform.NewStubEmailSender(logger, !isProd)
	if !isProd {
		logger.Warn("email delivery is a stub: verification codes are written to logs")
	}
	if cfg.AliyunSMSAccessKeyID == "" || cfg.AliyunSMSAccessKeySecret == "" {
		logger.Warn("SMS delivery is not configured: phone verification codes will fail")
	}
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
	chatHub := ws.NewHub(logger, 30*time.Second)
	notifyHub := ws.NewHub(logger, 30*time.Second)

	// 7) Domain services — every domain is backed by a real pgx/Redis repo.
	userRepo := user.NewRepository(pool)
	userSvc := user.NewServiceWithVCode(userRepo, smsSvc)
	// L3-L4: real pgx-backed pet + lostpet repos; pet service verifies
	// ownership of a pet before a lost record is published for it (问题1).
	petSvc := pet.NewServiceWithVCode(pet.NewRepository(pool), smsSvc, userSvc)
	lostpetSvc := lostpet.NewServiceWithPetVerifier(lostpet.NewRepository(pool), petVerifierAdapter{svc: petSvc})
	deviceSvc := device.NewServiceWithVCode(device.NewRepository(pool), smsSvc, userSvc)
	// L5-L7: real pgx-backed social repo (Follow/Unfollow/Block/Unblock/List*).
	socialSvc := social.NewService(social.NewRepository(pool))
	uploadURLSecret := cfg.UploadURLSecret
	if uploadURLSecret == "" {
		uploadURLSecret = cfg.SignSecret
	}
	uploadSvc := upload.NewService(
		upload.NewLocalDiskStorage(cfg.UploadDir, logger),
		upload.Config{
			UploadDir: cfg.UploadDir, BaseURL: cfg.UploadBaseURL,
			URLSecret: uploadURLSecret, URLTTL: cfg.UploadURLTTL,
		},
	)

	// Chat/notify services (real pgx-backed repos; 修复问题20: offline msgs).
	chatSvc := chat.NewService(chat.NewRepository(pool), chatHub)
	notifySvc := notify.NewService(notify.NewRepository(pool), notify.NewFCMClientAdapter(cfg.FCMServiceAccountFile), notifyHub)

	// 8) Build handlers.
	authHandler := auth.NewHandler(authSvc, logger, limiter, auth.LoginPolicy{
		MaxAttempts: cfg.LoginMaxAttempts, Window: cfg.LoginWindow,
	})
	userHandler := user.NewHandler(userSvc, smsSvc, cfg.TrustProxy, logger)
	petHandler := pet.NewHandler(petSvc, logger)
	lostpetHandler := lostpet.NewHandler(lostpetSvc, logger)
	deviceHandler := device.NewHandler(deviceSvc, logger)
	socialHandler := social.NewHandler(socialSvc, logger)
	chatHandler := chat.NewHandler(chatSvc, logger)
	notifyHandler := notify.NewHandler(notifySvc, logger)
	uploadHandler := upload.NewHandler(uploadSvc, logger)
	smsHandler := sms.NewHandler(smsSvc, logger, cfg.TrustProxy)
	configHandler := userconfig.NewHandler(userconfig.NewRepository(pool), logger)
	// L1 stateless read handlers (public).
	zoneHandler := zone.NewHandler(zone.NewRepository(pool), logger)
	breedHandler := breed.NewHandler(breed.NewRepository(pool), logger)
	avatarHandler := avatar.NewHandler(avatar.NewRepository(pool), logger)
	snHandler := sn.NewHandler(cfg.TagInfoBaseURL, logger)

	// 9) The one canonical router topology (shared with test/api).
	r := app.NewRouter(app.Deps{
		Logger:             logger,
		SignSecret:         cfg.SignSecret,
		CORSOrigins:        cfg.CORSOrigins(),
		AuthVerifier:       authVerifierAdapter{svc: authSvc},
		UploadDir:          cfg.UploadDir,
		UploadURLSecret:    uploadURLSecret,
		UploadLegacyPublic: cfg.UploadLegacyPublic,
		RateLimiter:        limiter,
		AuthRateLimit:      cfg.AuthRateLimit,
		TrustProxy:         cfg.TrustProxy,
		HealthChecks: map[string]httpserver.CheckFunc{
			"postgres": func(ctx context.Context) error { return pool.Ping(ctx) },
			"redis":    func(ctx context.Context) error { return rdb.Ping(ctx).Err() },
		},
		PublicWrites: []app.Mounter{authHandler, smsHandler},
		PublicReads:  []app.Mounter{zoneHandler, breedHandler, avatarHandler, snHandler},
		Authenticated: []app.Mounter{
			userHandler, petHandler, lostpetHandler, deviceHandler,
			socialHandler, chatHandler, notifyHandler, configHandler,
		},
		AuthenticatedUnsigned: []app.Mounter{uploadHandler},
	})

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

// authVerifierAdapter adapts auth.Service to the router's TokenVerifier interface.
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
