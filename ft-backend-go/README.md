# FurTrax Go Backend (`ft-backend-go`)

A ground-up rewrite of the legacy Java Spring Boot backend (`ft-backend/`) in Go.
This is a clean-room reimplementation: the old Java code is untouched.

## Stack

| Concern        | Choice                                            |
| -------------- | ------------------------------------------------- |
| Language       | Go 1.22+                                          |
| Router         | `github.com/go-chi/chi/v5`                        |
| DB             | `pgx/v5` + `sqlc` (compile-time type-safe SQL)    |
| Redis          | `redis/go-redis/v9`                               |
| WebSocket      | `nhooyr.io/websocket`                             |
| JWT            | `golang-jwt/jwt/v5`                               |
| Validation     | `go-playground/validator`                         |
| Migrations     | `golang-migrate/migrate`                          |
| Testing        | `stretchr/testify` + `testcontainers-go`          |
| Config         | `caarlos0/env` (env vars; secrets never committed) |
| Logging        | `log/slog` (stdlib)                               |
| Runtime image  | `gcr.io/distroless/static` (multi-stage Docker)   |

## Project layout

```
ft-backend-go/
├── cmd/{api,migrate}/        # entry points
├── internal/                 # business modules (handler/service/repository)
│   ├── auth/  user/  pet/  lostpet/  device/  social/
│   ├── chat/  notify/  upload/  config/  sms/
│   └── signature/  platform/
├── pkg/                      # reusable infrastructure
│   ├── httpserver/  postgres/  redisx/  ws/  ratelimit/  observability/
├── migrations/               # golang-migrate .sql files
└── deploy/                   # Dockerfile + docker-compose
```

## Getting started

### Prerequisites
- Go 1.22+ (`go version`)
- PostgreSQL 14+ with the PostGIS extension
- Redis 6+
- `golang-migrate` CLI (for running migrations): `go install -tags 'postgres' github.com/golang-migrate/migrate/v4/cmd/migrate@latest`

### First-time setup
```bash
cd ft-backend-go
cp .env.example .env      # fill in real secrets (修复问题4: 密钥绝不入仓库)
go mod tidy               # download deps (go.mod lists key deps; tidy resolves the rest)
```

### Run migrations
```bash
migrate -path migrations -database "$DB_DSN" up
```

### Run the API
```bash
go run ./cmd/api
```
Health check: `GET http://localhost:8080/healthz`

### Run the migrate tool (alternative)
```bash
go run ./cmd/migrate up     # apply all pending migrations
go run ./cmd/migrate down 1 # revert one migration
```

## Testing
```bash
go test ./...
go test ./internal/auth/...   # JWT unit tests
```

## Lint / format
```bash
go vet ./...
gofmt -l .
```

## Docker
```bash
docker compose -f deploy/docker-compose.yml up --build
```

## Environment variables
See `.env.example` for the full list. Secrets (`JWT_SECRET`, `SIGN_SECRET`, DB/Redis
credentials, Aliyun/FCM/FB/Google keys) are read **only** from the environment and are
never committed to the repository (fixes PROJECT_REVIEW.md issue 4).

## How this codebase avoids the 20 issues from PROJECT_REVIEW.md

| #  | Issue                                       | Fix in this codebase                                             |
|----|---------------------------------------------|------------------------------------------------------------------|
| 1  | Hardcoded `1L` userID (IDOR)                | `pkg/httpserver/middleware.go` AuthMiddleware parses JWT → ctx  |
| 2  | `password NOT NULL` breaks passwordless reg | `migrations/000001_init_schema.up.sql`: `password` nullable     |
| 3  | `thirdPartyLogin` creates new user each time | `internal/auth/thirdparty.go`: calls FB/Google API for `sub`   |
| 4  | Hardcoded secrets in repo                    | `.env.example` placeholders only; env-var parsing               |
| 5  | WS token in URL + CORS `*`                  | `pkg/ws/hub.go`: token via header; origins configured           |
| 6  | No rate limit on SMS                         | `pkg/ratelimit/tokenbucket.go` + `internal/sms/`                |
| 7  | User info endpoint no authz                  | `internal/user/handler.go` checks `userID == ctx userID`        |
| 8  | Missing input validation                     | DTOs use `go-playground/validator` tags                         |
| 9  | Phone stored in email field                  | `users.phone` unique index; separate column                    |
| 10 | Path concatenation bug                       | `internal/upload/`: uses `path.Join`                            |
| 11 | prod profile self-activating                 | N/A (Go); config via env only                                    |
| 12 | Dockerfile references missing mvnw           | `deploy/Dockerfile`: multi-stage Go build                       |
| 13 | compose mounts missing init.sql              | `deploy/docker-compose.yml`: no bad mount; migrations run in app |
| 14 | nearby lost pets no status filter            | `lost_pets.status` column; query filters `status='LOST'`        |
| 15 | `target/` committed                          | `.gitignore`; no build artifacts committed                      |
| 16 | Duplicate V0/V1 controllers                  | Single handler per domain                                        |
| 17 | Inconsistent response format                 | `pkg/httpserver/response.go` StandardResponse                   |
| 18 | Zero tests                                   | `internal/auth/jwt_test.go` + more to come                       |
| 19 | Error messages leak internals                | `pkg/httpserver/response.go` AppError: safe message, log detail  |
| 20 | WS keyed by petId (overwrites multi-device)  | `pkg/ws/hub.go`: `Map[userID]Set[conn]`                         |
