# syntax=docker/dockerfile:1
# ============================================================================
# Multi-stage Dockerfile for FurTrax Go backend.
# 修复 PROJECT_REVIEW.md 问题12：不依赖 mvnw / .mvn；用真实 Go 构建。
# ============================================================================

# ---- Builder ----
FROM golang:1.22-alpine AS builder

# git + ca-certificates needed for module fetching and TLS
RUN apk add --no-cache git ca-certificates

WORKDIR /src

# Cache module layer: copy go files first
COPY go.mod go.sum* ./
RUN go mod download || true

# Copy source
COPY . .

# Build a static binary (CGO disabled for distroless)
ENV CGO_ENABLED=0 GOOS=linux GOARCH=amd64
RUN go build -trimpath -ldflags="-s -w" -o /out/api ./cmd/api \
 && go build -trimpath -ldflags="-s -w" -o /out/migrate ./cmd/migrate

# ---- Runtime ----
# distroless/static: no shell, tiny attack surface
FROM gcr.io/distroless/static:nonroot

WORKDIR /app

# Non-root user (distroless nonroot is UID 65532)
COPY --from=builder --chown=nonroot:nonroot /out/api      /app/api
COPY --from=builder --chown=nonroot:nonroot /out/migrate  /app/migrate
COPY --from=builder --chown=nonroot:nonroot /src/migrations /app/migrations

USER nonroot:nonroot

EXPOSE 8080

ENTRYPOINT ["/app/api"]
