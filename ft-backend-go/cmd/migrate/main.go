// Package main is the migration tool entry point. It applies or reverts
// golang-migrate SQL migrations from the migrations/ directory.
//
// Usage:
//
//	go run ./cmd/migrate up       # apply all pending migrations
//	go run ./cmd/migrate down [N] # revert N (default 1) migrations
//	go run ./cmd/migrate version   # print current migration version
//	go run ./cmd/migrate force V   # force version V
//
// DB_DSN env var selects the target database.
package main

import (
	"errors"
	"fmt"
	"log/slog"
	"os"
	"path/filepath"

	"github.com/golang-migrate/migrate/v4"
	_ "github.com/golang-migrate/migrate/v4/database/postgres"
	_ "github.com/golang-migrate/migrate/v4/source/file"

	"github.com/FurTrax/ft-backend-go/pkg/observability"
)

func main() {
	logger := observability.New(observability.Config{Level: "info", Format: "text"})

	dsn := os.Getenv("DB_DSN")
	if dsn == "" {
		logger.Error("DB_DSN env var is required")
		os.Exit(1)
	}

	// Resolve migrations directory relative to this binary's repo layout.
	migrationsPath, err := filepath.Abs("migrations")
	if err != nil {
		logger.Error("resolve migrations path", slog.Any("err", err))
		os.Exit(1)
	}

	m, err := migrate.New("file://"+migrationsPath, dsn)
	if err != nil {
		logger.Error("init migrate", slog.Any("err", err))
		os.Exit(1)
	}
	defer m.Close()

	args := os.Args[1:]
	if len(args) == 0 {
		usage()
		os.Exit(1)
	}

	switch args[0] {
	case "up":
		if err := m.Up(); err != nil && !errors.Is(err, migrate.ErrNoChange) {
			logger.Error("migrate up", slog.Any("err", err))
			os.Exit(1)
		}
		logger.Info("migrations applied")
	case "down":
		n := 1
		if len(args) >= 2 {
			_, _ = fmt.Sscanf(args[1], "%d", &n)
		}
		if err := m.Steps(-n); err != nil {
			logger.Error("migrate down", slog.Any("err", err))
			os.Exit(1)
		}
		logger.Info("migrations reverted", slog.Int("steps", n))
	case "version":
		v, dirty, err := m.Version()
		if err != nil {
			logger.Error("get version", slog.Any("err", err))
			os.Exit(1)
		}
		fmt.Printf("version=%d dirty=%v\n", v, dirty)
	case "force":
		if len(args) < 2 {
			logger.Error("force requires a version argument")
			os.Exit(1)
		}
		var v int
		_, _ = fmt.Sscanf(args[1], "%d", &v)
		if err := m.Force(v); err != nil {
			logger.Error("force version", slog.Any("err", err))
			os.Exit(1)
		}
		logger.Info("forced version", slog.Int("version", v))
	default:
		usage()
		os.Exit(1)
	}
}

func usage() {
	fmt.Fprintln(os.Stderr, `Usage: migrate <command> [args]

Commands:
  up          Apply all pending migrations.
  down [N]    Revert N migrations (default 1).
  version     Print current migration version.
  force V     Force the database to version V.

Environment:
  DB_DSN      PostgreSQL connection string (required).`)
}
