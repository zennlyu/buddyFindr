// Package postgres provides the pgx connection pool and query helpers.
package postgres

import (
	"context"
	"fmt"
	"log/slog"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"
)

// Config holds pgxpool configuration parsed from env.
type Config struct {
	DSN      string `env:"DB_DSN" envDefault:"postgres://furtrax:furtrax@localhost:5432/furtrax?sslmode=disable"`
	MaxConns int32  `env:"DB_MAX_CONNS" envDefault:"20"`
}

// NewPool creates a configured pgxpool.Pool and pings it.
func NewPool(ctx context.Context, cfg Config, logger *slog.Logger) (*pgxpool.Pool, error) {
	pcfg, err := pgxpool.ParseConfig(cfg.DSN)
	if err != nil {
		return nil, fmt.Errorf("parse db dsn: %w", err)
	}
	if cfg.MaxConns > 0 {
		pcfg.MaxConns = cfg.MaxConns
	}
	pcfg.MaxConnLifetime = time.Hour
	pcfg.MaxConnIdleTime = 30 * time.Minute

	pool, err := pgxpool.NewWithConfig(ctx, pcfg)
	if err != nil {
		return nil, fmt.Errorf("create pool: %w", err)
	}

	pingCtx, cancel := context.WithTimeout(ctx, 5*time.Second)
	defer cancel()
	if err := pool.Ping(pingCtx); err != nil {
		pool.Close()
		return nil, fmt.Errorf("ping db: %w", err)
	}

	logger.Info("postgres pool ready",
		slog.Int("max_conns", int(pcfg.MaxConns)),
		slog.String("host", pcfg.ConnConfig.Host),
	)
	return pool, nil
}
