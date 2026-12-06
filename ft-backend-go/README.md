# FurTrax Go Backend (`ft-backend-go`)

Go 1.22 重写版后端（旧 Java Spring Boot 已归档到 `../archived/ft-backend-java/`）。
对外接口以 `../api/openapi.yaml` 为准；本文件只讲**怎么跑、代码在哪、哪些规则不能破**。

## 技术栈（真实依赖）

| 关注点 | 选择 |
|---|---|
| 路由 | `github.com/go-chi/chi/v5` |
| 数据库 | `pgx/v5`（手写 SQL；**没有 sqlc**） |
| Redis | `redis/go-redis/v9` |
| WebSocket | `nhooyr.io/websocket` |
| JWT | `golang-jwt/jwt/v5` |
| 校验 | `go-playground/validator` |
| Migration | `golang-migrate/migrate`（`cmd/migrate`） |
| 配置 | `caarlos0/env`（唯一加载点 `internal/configapp`） |
| 日志 | `log/slog` |
| 测试 | 标准库 `testing` + `stretchr/testify`（**无 testcontainers**） |
| 运行镜像 | `gcr.io/distroless/static`（多阶段构建） |

## 目录与职责

```
ft-backend-go/
├── cmd/api/           # 唯一组装点：router、middleware、依赖注入、优雅退出
├── cmd/migrate/       # golang-migrate CLI
├── internal/<domain>/ # 每个领域：handler + service + repo(.sql) + dto/errors
├── internal/configapp/# 环境变量加载 + 启动校验（唯一）
├── pkg/httpserver/    # HTTP 边界唯一实现：信封/身份/解码/中间件/CORS
├── pkg/ws/            # WS Hub（userID → Set[conn] 多设备）
├── pkg/{postgres,redisx,ratelimit,observability}/
├── migrations/        # 唯一 schema 来源
├── test/api/          # 105 个 HTTP 集成测试（in-memory repo + 真实 chi/JWT/WS）
└── deploy/            # Dockerfile + 唯一 docker-compose
```

领域：`auth` `user` `pet` `lostpet` `device` `social` `chat` `notify` `sms` `upload`
`config`（用户配置）`zone` `breed` `avatar` `sn` `platform`。

## 快速开始

```bash
# 基础设施（唯一 compose 文件）
docker compose -f deploy/docker-compose.yml up -d postgres redis

cp .env.example .env       # 必须填 JWT_SECRET / SIGN_SECRET / DB_DSN
go run ./cmd/migrate up
go run ./cmd/api            # GET http://localhost:8080/healthz
```

PostgreSQL 使用 **PostGIS**（`postgis/postgis:16-3.4`）；migration 创建扩展与
`GEOGRAPHY(POINT,4326)` 列。不要用无 PostGIS 的镜像。

## 验证

```bash
gofmt -l .                  # 必须无输出（CI 门禁）
go vet ./...
CGO_ENABLED=0 go test -count=1 ./...    # 受限沙箱需要；本机可省略 CGO_ENABLED
```

## 环境变量

见 `.env.example`。加载与默认值**只**在 `internal/configapp/config.go`；
其他包不得声明 `env:` 标签。`Config.Validate()` 在启动时强制要求
`JWT_SECRET`（≥32 字节）、`SIGN_SECRET`、`DB_DSN`，缺失即退出。

## 不可破坏的边界（见 docs/ARCHITECTURE.md）

- HTTP 信封/身份/解码/CORS 只存在于 `pkg/httpserver`；领域包不得重复实现。
- `repo*.go` 不导入 `pkg/httpserver`；`handler` 不直接用 `pgx`。
- 领域间只通过接口适配协作（如 `lostpet.PetVerifier`），禁止跨域直接引用 repo。
- 写请求必须经过 `SignMiddleware`；受保护路由必须经过 `AuthMiddleware`。
- 唯一 router 组装点是 `cmd/api/main.go`（`test/api` 目前有一份镜像，待合并）。

## 契约与已知漂移

`../api/openapi.yaml` 是契约。当前已知偏差（跟踪于 `docs/TASK_POOL.md`）：

- 契约有、Go 未实现：`tag/*`、`tags`、`email/login`、`email/vcode`、`vcode/detach`。
- Go 有、契约未记录：`DELETE /v1/collar/{cid}`、`/healthz`、`/uploads/*`。
- `GET /v1/lost/{pet_id}` 在契约中写作 `{tag_id}`（语义不同，待统一）。

## 安全基线

- 密钥只来自环境变量；`.env` 不入库。
- 用户身份只来自 `httpserver.UserIDFromRequest`（JWT），绝不信任请求体里的 userid。
- 响应错误只返回安全文案；内部错误只进日志。
- WS token 走 `Authorization`/`Sec-WebSocket-Protocol` 头，绝不走 URL query。
- 旧 Java 审查的 20 项问题已迁入 `docs/history/PROJECT_REVIEW_2026-07.md`；
  未闭环项（密钥轮换等）在 `docs/TASK_POOL.md`。
