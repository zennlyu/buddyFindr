# 🐾 FurTrax / BuddyFindr

宠物社交 + GPS 追踪产品。Go 后端 + Flutter App + OpenAPI 契约。

## 🧭 先看仓库拓扑（重要）

当前是 **monorepo**（REPO-01，ADR-0001）：

| 目录 | 内容 | 当前状态 |
|---|---|---|
| `ft-backend-go/` | Go 后端 | ✅ 活跃 |
| `api/` | OpenAPI 契约 | ✅ 活跃 |
| `followcat/` | Flutter App（subtree 保留历史） | ✅ 活跃 |
| `archived/followcat_web/` | Vue 2 吊牌网页只读快照 | 📦 归档，不构建（ADR-0005） |
| `archived/ft-backend-java/` | 旧 Java 后端 | 📦 归档 |

CI：`.github/workflows/backend-ci.yml` + `.github/workflows/app-ci.yml`。
旧的独立 `followcat_web/` 源仓库可删除；归档副本已包含所需参考。

## 🚀 快速开始

### 方式一：Demo（无需后端 / 密钥）

```bash
cd followcat
flutter pub get
flutter run            # 默认 Demo：不连后端、不初始化 Firebase、不申请定位
```

判定规则（`lib/core/config/demo_config.dart`）：未传 `SIGN_SECRET` 或显式
`--dart-define=DEMO_MODE=true` → Demo。`DemoAdapter` 直接返回 Go 后端的
`StandardResponse {code,message,reason,data}` 信封，完整网络/解析链路离线运行。

### 方式二：接入真实 Go 后端

```bash
# 1) 基础设施（唯一 compose 文件）
docker compose -f ft-backend-go/deploy/docker-compose.yml up -d postgres redis

# 2) 配置并运行后端
cd ft-backend-go
cp .env.example .env               # 填入真实密钥（绝不入库）
go run ./cmd/migrate up
go run ./cmd/api                   # GET http://localhost:8080/healthz

# 3) App 连真实后端
cd ../followcat
flutter run --dart-define=SIGN_SECRET=<your-sign-secret> \
            --dart-define=API_BASE_URL=http://localhost:8080
```

> `ft-backend-go/.env` 至少需要 `JWT_SECRET`（≥32 字节）、`SIGN_SECRET`、`DB_DSN`；
> 缺失时进程启动即失败（`internal/configapp`）。

## ✅ 功能

- 用户：邮箱/短信验证码/第三方登录，JWT 双令牌
- 宠物档案、多宠物、品种、状态
- 走失发布、PostGIS 附近查询、收藏
- 设备（项圈）绑定、GPS/轨迹、FCM 推送
- 社交（关注/拉黑）+ WebSocket 聊天/通知（多设备、离线消息）
- 请求签名（FC-Sign HMAC-MD5）+ Bearer 鉴权

## 🏭 后端

- 路由 `chi`；DB `pgx/v5`；Redis `go-redis`；WS `nhooyr.io/websocket`；JWT `golang-jwt/v5`
- 统一 `StandardResponse` 信封；所有写请求带 FC-Sign；受保护路由带 Authorization
- 测试：`go test ./...`（`CGO_ENABLED=0` 于受限沙箱；含 105 个 HTTP 集成测试）
- 细节：[`ft-backend-go/README.md`](ft-backend-go/README.md)

验证基线：

```bash
cd ft-backend-go
gofmt -l . && go vet ./... && go test -count=1 ./...
cd ../followcat && dart analyze     # 0 errors
```

## 📜 契约

[`api/openapi.yaml`](api/openapi.yaml) 是唯一对外接口定义（当前 72 paths / 80 operations /
73 schemas）。每条 200 响应都通过 `allOf` 引用统一的 `StandardResponse` 信封（`data` 内声明负载形状）。
路由↔契约由 `test/api/contract_test.go` 双向校验，信封由 `scripts/contract_lint.py` 强制；
剩余漂移只有 tag/email 家族（契约有、Go 未实现），跟踪于
[`docs/TASK_POOL.md`](docs/TASK_POOL.md) 的 `API-01`。

## 📚 文档地图

| 文档 | 用途 |
|---|---|
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | 当前真实架构、模块边界、修改定位指南 |
| [`docs/TASK_POOL.md`](docs/TASK_POOL.md) | 唯一任务/决策清单（含 blocked 项） |
| [`docs/PROGRESS.md`](docs/PROGRESS.md) | 已完成的治理与验证证据 |
| [`docs/adr/`](docs/adr/) | 架构决策记录 |
| [`docs/hardware/`](docs/hardware/) | 硬件方案与决策日志 |
| [`docs/history/`](docs/history/) | 过期文档/会话日志（只读，勿作为现状依据） |
| [`ft-backend-go/docs/L8_DECOMMISSION_PLAN.md`](ft-backend-go/docs/L8_DECOMMISSION_PLAN.md) | Java 后端下线的运维 runbook |

## 🗄️ 归档

`archived/ft-backend-java/` 是已下线的 Java Spring Boot 后端（L8 绞杀者迁移），
只读参考；生产切流属运维动作，见 L8 runbook。

## 🤝 贡献

- 任何跨端改动：同时更新 `api/openapi.yaml` 与调用方，并跑契约检查（待建立）。
- 不新增平行实现；先查 [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) §8 的“已删除平行实现”清单。
- 许可证见 [`LICENSE`](LICENSE)。
