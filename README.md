# 🐾 BuddyFindr / FurTrax

宠物社交 + GPS 追踪应用。后端由 Java Spring Boot 重写为 **Go**（`ft-backend-go/`），移动端为 **Flutter**（`followcat/`）。

> **Demo 模式（默认）**：App 无需任何后端、密钥或第三方服务即可跑起来 —— 内置 `DemoAdapter` 直接返回 Go 后端的 `StandardResponse {code,message,data}` 信封，完整网络/解析链路（`FComposer → FRequestCallback.parse`）零改动离线运行。适合快速预览与 CI。

## 🧭 仓库结构

```
.
├── ft-backend-go/          # ✅ 当前活跃后端（Go 1.22+ / chi / pgx / redis）
├── archived/
│   └── ft-backend-java/    # 🗄️ 已下线的旧 Java Spring Boot 后端（归档，见下方说明）
├── followcat/              # Flutter 客户端（Dart 3 / Flutter 3.x）
├── api/openapi.yaml        # Go 后端 OpenAPI 3.0 契约（70 路径 / 103 schemas）
├── DESIGN_HARDWARE.md      # 宠物硬件设计方案（路线对比/BOM/路线图/华强北采购/AI 功能）
├── docker-compose.yml      # Postgres + Redis（后端基础设施）
└── .github/workflows/      # backend-ci.yml (Go) + app-ci.yml (Flutter)
```

## 🚀 快速开始

### 方式一：Demo（无需后端 / 密钥）

```bash
cd followcat
flutter pub get
flutter run            # 默认即 Demo 模式：不连后端、不初始化 Firebase、不申请定位
```

判定规则（`lib/core/config/demo_config.dart`）：
- 未传入 `SIGN_SECRET` dart-define → Demo 自动开启；
- 或显式 `flutter run --dart-define=DEMO_MODE=true`。

Demo 模式下：`/v1/breeds`、`/v1/login`、`/v1/user/<id>`、`/v1/pets/<id>` 等返回固定的 `StandardResponse` 信封（`code:0, message:"ok"`），整套 UI 与数据流可正常浏览。

### 方式二：接入真实 Go 后端

```bash
# 1) 启动基础设施
docker compose up -d postgres redis

# 2) 配置并运行后端
cd ft-backend-go
cp .env.example .env    # 填入真实密钥（绝不入库）
go run ./cmd/migrate up
go run ./cmd/api        # 健康检查 GET http://localhost:8080/healthz

# 3) 用真实后端跑 App
cd ../followcat
flutter run --dart-define=SIGN_SECRET=<your-sign-secret> \
            --dart-define=API_BASE_URL=http://localhost:8080
```

## ✅ 功能特性

- 🔐 用户管理（邮箱 / 短信验证码 / 第三方登录，JWT 双令牌）
- 🐕 宠物档案、多宠物、品种、状态
- 🚨 走失宠物发布、GPS 定位、附近走失查询
- 📱 设备（项圈）管理、FCM 推送
- 💬 社交（关注/粉丝/拉黑）+ WebSocket 聊天/通知（多设备、离线消息）
- 🔒 请求签名（FC-Sign HMAC-MD5）+ Bearer 鉴权

## 🏭 后端（Go）

详见 [`ft-backend-go/README.md`](ft-backend-go/README.md)。要点：

- 路由 `chi`；DB `pgx/v5`；Redis `go-redis`；WS `nhooyr.io/websocket`；JWT `golang-jwt/v5`
- 统一 `StandardResponse` 信封；所有写请求带 FC-Sign；受保护路由带 Authorization
- 测试：`go test ./...`（`-race`，含 105 个 HTTP 集成测试）

## 📜 Java 后端下线说明（L8 绞杀者迁移）

旧 Java Spring Boot 后端已完成向 Go 的迁移，并按下线计划 **归档** 至
`archived/ft-backend-java/`（保留历史，可回退）。代码层面已无任何外部引用；
CI（`.github/workflows/backend-ci.yml`）仅构建 Go 后端，Java 构建管道已移除。

> 生产切流（nginx 灰度、Postman 契约回归、24h 观察）属运维动作，需另行在部署环境执行；
> 详见 `ft-backend-go/docs/L8_DECOMMISSION_PLAN.md`。本仓库当前聚焦代码级下线 + Demo 可跑。

## 🤝 贡献

欢迎提交 Issue / Pull Request。许可证见 `LICENSE`。
