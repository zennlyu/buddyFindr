# FurTrax 架构地图（Current State）

> 状态：**治理进行中**（2026-12）。本文件描述“现在真实的样子”，不是理想蓝图。
> 变更本文件的前提：架构决策已落地并合并。历史与决策考古见 [`history/`](history/)。

---

## 1. 产品与运行时

宠物社交 + GPS 追踪。一条业务链路横跨四个部分：

```
Flutter App (followcat)          Go API (ft-backend-go)            Postgres (PostGIS) + Redis
 页面 / 控制器  ── HTTP+FC-Sign ──▶  handler → service → repo  ──▶  users/pets/collars/lost_pets/
  Dio + envelope  ── WS(Bearer) ──▶  chat/notify WS hub        ──▶  gps_points/chat_*/push_messages
        │                                   │
        └── OpenAPI 契约（api/openapi.yaml）─┘（唯一对外接口定义）
```

- Demo 模式：未提供 `SIGN_SECRET` 时 App 自动离线运行（`DemoAdapter` 返回标准信封），无需后端。
- 旧 Vue 2 网站在 `followcat_web/`，**不是当前产品的一部分**（见 ADR-0005）。

## 2. 仓库拓扑（当前现实，重要）

| 仓库 | 路径 | 内容 | 是否被上层 Git 跟踪 |
|---|---|---|---|
| 上层（umbrella） | `FurTrax/` | Go 后端、OpenAPI、归档 Java、docs | — |
| App | `followcat/` | Flutter 客户端（独立 `.git`，独立 remote） | **否**（被上层 `.gitignore` 忽略） |
| Web（legacy） | `followcat_web/` | Vue 2 吊牌网页（独立 `.git`） | **否** |

后果：
- `git clone` 上层仓库**拿不到 App**；上层 CI 无法构建 App。
- 三个仓库的 “commit” 语义不同；并行 Agent 必须进入各自目录操作。
- 上层 `git add followcat` 会写入一个 gitlink 并静默丢掉 App 文件——已被 `.gitignore` 阻止。

> 决策未定：是否合并为真正 monorepo（subtree/submodule）。见 [ADR-0001](adr/0001-repository-topology.md) 与 [`TASK_POOL.md`](TASK_POOL.md) 的 `REPO-01`。

## 3. 后端（`ft-backend-go/`）

### 3.1 分层与依赖方向

```
cmd/api ──▶ internal/<domain>/handler ──▶ service ──▶ repository ──▶ pgx / Redis
   │                    │                    │
   └────────────────────┴──▶ pkg/httpserver（信封/中间件/身份/解码）
                            pkg/ws（Hub/Conn）
                            pkg/{postgres,redisx,ratelimit,observability}
```

规则（已生效的少数几条）：
- `handler` 不直接使用 `pgx`；SQL 只在 `repo*.go`。
- `repo` 不依赖 `pkg/httpserver`。
- 领域包之间只允许共享内核依赖（当前：`auth/user → secpass`）。
- 跨域协作通过接口适配（例如 `lostpet` 通过 `PetVerifier` 验证宠物归属）。

### 3.2 领域包

| 包 | 职责 | 备注 |
|---|---|---|
| `auth` | 注册/登录/JWT/第三方/验证码校验 | `repository.go` 实际含类型+错误+JWT 配置（命名待治理） |
| `user` | 用户资料、偏好、注销 | 所有权校验目前在 handler 与 service 各一处 |
| `pet` / `lostpet` | 宠物 CRUD、走失发布/附近/收藏 | PostGIS `ST_DWithin` |
| `device` | 项圈、GPS、轨迹、图片、邻居 | 最大领域；无 service 单测 |
| `social` | 关注/拉黑 | |
| `chat` / `notify` | WS 聊天/推送、离线消息 | `chat/repository.go` 实际是 service 实现（命名待治理） |
| `sms` | 验证码 + Redis 限流 | |
| `upload` | multipart → 本地磁盘 | `UPLOAD_BASE_URL` 已生效 |
| `userconfig` | 用户偏好配置 | 与 `configapp`（环境变量）明确区分 |
| `zone` / `breed` / `avatar` | L1 无状态读 | 无 service 层（薄读取，可接受但需统一） |
| `configapp` | 环境变量唯一加载点 | `Config.Validate()` 启动即校验 |
| `platform` | 阿里云短信/邮件/FCM 适配器（stub） | 真实 SDK 未接入 |

### 3.3 HTTP 边界（唯一标准实现）

`pkg/httpserver` 拥有且只拥有这些横切能力：
- `StandardResponse{code,reason,message,data}` + `RespondOK/RespondError`
- `UserIDFromRequest` / `UserIDFromContext`（身份）
- `PathID`（数字路径参数）
- `DecodeJSON`（解码 + `validator` 校验，统一 `VALIDATION_FAILED`）
- `SignMiddleware`（FC-Sign HMAC-MD5，仅写请求）、`AuthMiddleware`、`CORSMiddleware`、`Logger/Recover/RequestID`
- 领域包不得再各自实现上述任意一项（`internal/arch` 已强制）。

唯一路由组装点是 `internal/app.NewRouter`；`cmd/api/main.go` 与 `test/api`
共用它，`test/api/contract_test.go` 用 chi.Walk + OpenAPI 做双向 parity 棘轮。

## 4. App（`followcat/`）

### 4.1 分层（当前真实依赖）

```
main.dart → app.dart（FollowCatApp / GoRouter；eventBus 在 core/event_bus.dart）
  page/ ──▶ network/ ──▶ Dio/interceptors ──▶ 后端
        │                     └─▶ data/         │
        ├─▶ model/                             composer (envelope 解包)
        └─▶ data/observable.dart（仅复杂地图页）
  base_widget/ (无 network 依赖)
  data/ 按概念拆分：SessionStore / PetStore / SocialStore / LocationService /
        BreedCatalog / AppUiState / AuthController（仅登录编排）
```

`tool/arch_check.dart` 强制分层规则，当前 **0 条违规**：
- page 不再直接 import `network/service` 或 `network/composer`（页面通过 logic/service）；
- `base_widget` 不访问 `data`/`network`；
- `model` 不读取全局状态；
- `network` 不依赖 `base_widget`（不再弹 toast）。

### 4.2 状态与导航

- 入口是 `app.dart` 的 `FollowCatApp`：`GoRouter` + `MaterialApp.router`；
  路由表是 `FRoute.getPages`（`FRouteDef`，46 条）。
- 页面状态以 `ChangeNotifier` / `ValueNotifier` 为主；复杂地图页使用
  `data/observable.dart` 的 `Observable` 原语。
- 兼容层 `compat/getx_shim.dart` **已删除**；`Get.*`、`Get.put`、`GetBuilder`、
  `Obx` 在 App 内均为 **0**，CI 断言 shim 文件不存在。见 [ADR-0004](adr/0004-app-state-and-routing.md)。
- 死代码治理：`tool/reachable_check.dart` 在 CI 中要求所有 `lib/**.dart` 从 `main.dart` 可达。

### 4.3 设计系统

- 颜色 token 在 `common/f_color.dart`（39 个 token）；裸 `Color(0x..)`/`Colors.*` 仅剩 **102 处**，
  `tool/ui_rules.dart` 基线只允许下降。
- 文本样式/间距/圆角仍有大量内联；硬编码 CJK 字符串 0 处，基线只允许下降。
- 弹窗统一走 `PopupWindow.showSheet`；toast 统一 `FTips`/OKToast；loading 统一 `FLoading`。
  禁止新增并行实现。

## 5. 契约与数据所有权

| 概念 | 权威来源 | 说明 |
|---|---|---|
| HTTP 接口 | `api/openapi.yaml` | 72 paths / 80 ops；与 Go 路由双向 parity 由测试强制；tag/email 家族已从契约删除（API-01） |
| 响应信封 | `pkg/httpserver.StandardResponse` | `code=0` 成功；错误时 `code` 复用 HTTP 状态；OpenAPI 中 80 条 200 响应全部以 `allOf` 引用 |
| 鉴权 | `pkg/httpserver.AuthMiddleware` + `auth.JWTManager` | Bearer access token；WS 同样用 header；multipart 上传仅 Bearer（ADR-0006） |
| 请求签名 | `pkg/httpserver.SignMiddleware`（服务端）/ `lib/core/util/fc_sign.dart`（客户端） | 仅写请求 |
| 数据库 schema | `ft-backend-go/migrations/000001_init_schema.up.sql` | 唯一 migration；`pkg/postgres/queries` 已删除（无 sqlc） |
| 环境变量 | `internal/configapp/config.go` + `.env.example` | 仅 `configapp` 解析 |
| App 构建期密钥 | `lib/core/config/app_secrets.dart`（仅 `SIGN_SECRET`） | 其余第三方密钥未使用，已删 |
| 硬件方案 | `docs/hardware/DESIGN_HARDWARE.md` + `decision-log.md` | 决策 D-001 待拍板 |

## 6. 修改定位指南（Locality of Change）

| 要改什么 | 只改这里 |
|---|---|
| 新增/修改 API 端点 | `api/openapi.yaml` + `internal/<domain>/{handler,service,repo}.go` + `cmd/api/main.go` 的 Mount（同一提交） |
| 响应/错误格式 | `pkg/httpserver/response.go`（领域层只返回 `AppError`/领域错误） |
| 身份解析 | `pkg/httpserver/request.go` |
| 环境变量 | `internal/configapp/config.go` + `.env.example` |
| 数据库 schema | `migrations/` 新 migration（禁止改历史 migration） |
| App 请求 | `lib/network/service/f_service.dart`（端点常量）+ `lib/core/util/fc_sign.dart`（签名） |
| App 主题色 | `lib/common/f_color.dart` + `theme.dart`（禁止新增裸色值） |
| 页面路由 | `lib/util/f_route.dart`（迁移期） |
| 文档 | 本文件 + `TASK_POOL.md` + `PROGRESS.md`；历史进 `history/` |

## 7. 验证命令

```bash
# 后端（沙箱内需要自定义缓存目录；本机可直接 go test）
cd ft-backend-go
gofmt -l .                 # 必须无输出
go vet ./...
CGO_ENABLED=0 go test -count=1 ./...   # 14 个包

# App
cd followcat
dart analyze               # 基线：0 errors（269 warnings / 2520 infos）
dart format --output=none --set-exit-if-changed lib test   # 尚未纳入 CI
dart test 或 flutter test  # 需要完整 Flutter 工具链

# 契约
python3 - <<'PY'  # 见 tool/contract_check.py（待建立）
PY
```

## 8. 已删除的平行实现（不要复活）

- `pkg/httpserver/server.go` 的第二套 router/shutdown（已删；唯一组装点是 `cmd/api/main.go`）。
- `pkg/ws/handler.go` 的 `/v1/ws` 第三套 WS 端点（已删；chat/notify 各自持有端点）。
- `cmd/api/noop_stubs.go` 的 9 个 noop repo（已删；全部使用真实 pgx repo）。
- `internal/signature` 的第三份 FC-Sign 实现（已删；`SignMiddleware` 唯一）。
- `pkg/postgres/queries/*.sql`（已删；无 sqlc 管线）。
- 6 份 `decodeJSON`、5 份 `parseID`、4 份 `ctxUserID`（已删；统一到 `pkg/httpserver`）。
- `pkg/ws/handler.go` 的第三套 WS 端点（已删）。
- chat/notify 各自一份的 `Hub`/`Conn` 接口与 4 个 adapter（已删；`pkg/ws.HubAPI` 唯一）。
- 根 `docker-compose.yml` 与根 `app-ci.yml`（已删；唯一 compose/CI 各自归位）。
- App 中 37 个对 `main.dart` 的反向 import（已删；`core/event_bus.dart`）。
- App 中 33 个零引用 Dart 文件、17 个未用依赖（已删）。
- `network → UI` 依赖（FComposer 的 toast/loading、FService 的 gallery 保存）；UI 反馈改由
  `FComposer.onError/onLoadingDismiss` 注入。
- `model → data` 依赖（PetInfo 的体重/性别展示、ChatInfo 的 isMy）；展示逻辑移到
  `util/weight_options.dart`、`common/pet_labels.dart`，身份由调用方传入。
- `base_widget` 中的 feature-specific sheet（chat/logout/pet/user_pet）已移入各自 feature。
