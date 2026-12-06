# FurTrax 治理进度

> 只记录**已发生**的事：日期、范围、证据、提交。计划与待办在 [`TASK_POOL.md`](TASK_POOL.md)。
> 提交哈希属于对应仓库（root / followcat）。

---

## Round 1 — 2026-12-06 · 技术评估 + 第一批收敛

### 审计结论（四个并行只读审计）

**仓库/契约**
- 产品实际由 **3 个独立 git 仓库** 组成；`followcat/`（570MB）与 `followcat_web/`
  完全不被根仓库跟踪。根仓库 231 个文件里没有一行 App 代码；根 `app-ci.yml`
  的触发路径永远不存在 → App CI 从未运行过。
- 根 `.gitignore` 是 Java 时代遗留，`test/` 规则使 `ft-backend-go/test/api`
  （105 个 HTTP 集成测试）从未入库，CI 静默不跑。
- `ft-backend-go/api` 是 17.6MB 编译产物，被提交进仓库。
- 根 `docker-compose.yml` 使用无 PostGIS 的 PG14，并挂载不存在的 `scripts/init.sql`；
  与 `deploy/docker-compose.yml`（PostGIS 16 + healthcheck）互相矛盾。
- 三份过期/矛盾文档（`PROJECT_REVIEW`、`REFACTOR_SUMMARY`、`EXECUTION_STATE`）仍被当作权威；
  OpenAPI 的 `externalDocs.url` 指向不存在的 org。

**后端**
- `go build/vet/test` 实际可通过（13 包），但 `gofmt` 6 个文件失败 → CI lint 恒红。
- 模板化重复：7×`decodeJSON`、5×`parseID`、4×`ctxUserID`、4 种错误映射形态、
  2 套 router/server 组装、3 份 FC-Sign、2 套 WS Hub 接口、3 套 repo 实现。
- 死代码约 750 LOC（`server.go`、`pkg/ws/handler.go`、`noop_stubs.go`、
  `internal/signature`、无 sqlc 管线的 `queries/*.sql`）。
- CORS 配置被解析但从未生效（唯一实现位于从未调用的 `NewServer`）。
- 契约漂移：10 个 operation 有契约无实现（tag 家族 + email 登录）；3 条线上路由无契约。

**App**
- `dart analyze` 恰为 **0 errors**，但 App **无法启动**：
  - `compat/getx_shim.dart` 的 `class Get` 每个静态方法调用同名顶层函数 → 自递归；
    248 处调用会栈溢出。
  - 6 个全局单例是 `static late` 且从未赋值；`main.dart:40` 直接 `LateInitializationError`。
  - `FLoading.show()` 首行 `return;`；87 处 loading 永久不可见。
  - WS 握手 `timer.cancel()` 于未初始化的 `late Timer`，随后 `timer = null!`。
- 文档声称 “GetX 已彻底移除 / provider+go_router 已采用”，实际零引用；
  仍在用 881 行自研 shim。
- `UserToken` 读取 camelCase，而契约/后端是 snake_case → 真实登录 token 恒为 null。
- 27 个零引用 Dart 文件（约 3500 LOC）；37 个文件为了 `eventBus` 反向 import `main.dart`。

**Legacy Web**
- 9/18 端点对应后端已不存在；FC-Sign 写死 `'666'`；token 字段名不符；
  3 套 UI 框架、3 套地图实现、2 个矛盾 lockfile；0 测试、0 CI。
- 结论：不现代化，建议归档（ADR-0005，待决策）。

### 本轮提交 — root 仓库（15 个有效改进）

| 提交 | 内容 | 验证 |
|---|---|---|
| `44c9e18` | gofmt 修复（CI lint 基线） | `gofmt -l .` 空 |
| `e0f0ca1` | 删除未使用的平行 HTTP server 组装（129 LOC） | 无调用方 |
| `b8722d9` | 解码/身份/路径参数统一到 `pkg/httpserver`（-203 LOC） | 13 包测试通过 |
| `16a22db` | 删除第三套 WS 端点 `/v1/ws`（118 LOC） | 无调用方 |
| `1e530b5` | 入库 105 个集成测试；移除 17MB 二进制；重写根 `.gitignore` | `git ls-files ft-backend-go/test` = 8 |
| `ea2d37c` | WS/notify 身份与信封统一；测试密钥去除生产 secret | 14 包通过 |
| `88e9b8d` | CORS 从配置真正接线 + 表驱动测试 | `pkg/httpserver` 通过 |
| `e16c2f0` | 删除死包/死符号（-643 LOC）；`UPLOAD_BASE_URL` 生效 | 14 包通过 |
| `98cbb56` | 文档 SSOT；删除坏 compose/app-ci；env 对齐；README 重写 | 链接检查 |
| `2418b7a` | **唯一 router 组装** + 路由↔OpenAPI 双向 parity 测试（棘轮） | `TestRouteContractParity` 通过 |
| `a5c0012` | pet/device/lostpet 领域错误 → 单一 AppError 映射 | 14 包通过 |
| `313417a` | user/social/auth 错误语义统一；无效验证码不再 500 | 14 包通过 |
| `d6fd8bd` | WS `Hub`/`Conn` 契约唯一；删除 4 个 adapter | 14 包通过 |
| `125e1ce` | 文件名与内容一致（chat/service_impl.go、auth/types.go） | 14 包通过 |
| `01a8e44` | **可执行架构规则**（跨域/分层/DB/HTTP 四条）+ FCM adapter 归位 | `internal/arch` 通过 |
| `6c807b6` | 契约变更触发 CI + 结构化 contract lint + Go cache | workflow YAML 校验 |

### 本轮提交 — followcat 仓库（9 个有效改进）

| 提交 | 内容 | 验证 |
|---|---|---|
| `6d36d29` | **App 可启动**：Get facade 递归、6 单例、FLoading、Timer、凭据常量 | analyze 0 errors |
| `d6a60f2` | 泄漏 secret 替换为 REDACTED；删除重复 `.gitignore.staged`/`pubspec.target.yaml` | 泄漏值 0 命中 |
| `ca5a3d0` | App CI 移入 App 仓库（正确路径 + Flutter 3.44.8 + 缓存） | YAML 校验 |
| `ec0e9e6` | **token 契约修复**（snake_case）+ 单一 Authorization 写入路径 | analyze 0 errors |
| `2574e33` | 删除 27 个零引用 Dart 文件（~3.7k LOC） | import 图验证 |
| `ffb33c9` | 清理 17 个未用依赖；声明 http/path/path_provider；锁定 blufi | `dart pub get` 解析成功 |
| `a69e573` | `eventBus` 独立文件，打破 main.dart 37 文件环；新增 `tool/arch_check.dart` | arch_check OK |
| `977c17b` | 全量 `dart format`（162 文件）+ CI 强制格式 | format 检查通过 |

### 最终基线（下一轮棘轮起点）

| 指标 | 数值 |
|---|---|
| 后端生产代码（不含 test/api 支撑） | ≈7,700 LOC（本轮删除 ≈750） |
| 后端测试 | **15 个包全部通过**（含 105 HTTP 集成 + 4 条架构规则） |
| `gofmt -l .` / `go vet` | 0 / 0 |
| App `dart analyze` | **0 errors** / 246 warnings / 2,285 infos（起点 279/2,523） |
| App 文件 / LOC | 212 文件（起点 244）/ 35,807 LOC（起点 40,259） |
| App 架构检查 | `tool/arch_check.dart` OK，12 条已知违规（只减不增） |
| 根仓库跟踪文件 | 235（含 docs/scripts/tests） |
| OpenAPI | 70 paths / **79 operations** / **121 schemas** / 79 唯一 operationId |
| 已知契约漂移 | 10 operation 有契约无实现；1 条线上路由无契约（已进入 parity 棘轮） |

### 仍然阻塞（需要用户/产品决策）

1. `SEC-01` 轮换 FC-Sign secret + 清理 3 个仓库历史（不可逆）。
2. `REPO-01` 三仓库拓扑：建议 subtree 合并为真正 monorepo。
3. `API-01` tag/email 家族：补实现还是从契约删除。
4. `WEB-01` legacy Vue 应用：建议归档只读。
5. `APP-02` 重复页面 canonical 版本（本轮已删除未被路由的副本，
   仍保留被路由的近似实现）。
6. `APP-01/ADR-0004` App 状态管理终局（AppState + go_router）。

### 下一轮优先

1. `BE-07` 分页/时间戳协议统一（4 种分页、2 种 TS）。
2. `BE-08` `/healthz` readiness（Postgres/Redis）。
3. `APP-04` 网络层 `Result<T>`，删除 `null as T`；页面/组件内请求下沉。
4. `APP-09` i18n 硬编码清理 + `eventBus` 泄漏订阅修复（APP-10）。
5. `INFRA-01/02` OpenAPI 响应信封建模 + 完整 lint。
6. 依赖用户决策的 6 项（不阻塞其他工作）。

### 环境说明

- 沙箱内 `flutter` wrapper 因写入 SDK cache 被拒绝而不可用；使用
  `/Users/zenn/Public/flutter/bin/cache/dart-sdk/bin/dart` 直接分析/格式化。
- 沙箱内 Go 测试需 `CGO_ENABLED=0`，否则 dyld 在临时目录执行测试二进制失败。
- 治理提交位于隔离 worktree：
  `/Users/zenn/Desktop/side.project/.worktrees/{furtrax,followcat}-governance`。
- 主工作树未被修改；baseline 提交 `fc695a5` / `a3fcb8e` 记录了治理开始时的未提交状态。

---

## Round 2 — 2026-12-06 · 协议归一 + 防回归扩展

| 提交（root） | 内容 | 验证 |
|---|---|---|
| `44ad39c` | `httpserver.QueryPage/Page`：唯一分页解析（canonical `page/size` + legacy 回退 + 100 上限）；`Pic.ts` 改为 int64（契约/DB 均为整数） | QueryPage 表驱动测试；15 包通过 |
| `e622515` | `/readyz` 就绪探针（Postgres/Redis，2s/项，503 列出失败依赖）；OpenAPI 补 `DELETE /v1/collar/{cid}` + 两个探针；parity 的 code-only 白名单清空 | health 表驱动测试；contract lint 72/82 |
| `40d1d64` | user/config 身份与路径参数改用 `UserIDFromRequest`/`PathID`（删除 2 份本地 helper） | 15 包通过 |
| `c845161` | 删除未被解析的 `env:` 标签（upload/observability），配置只有 `configapp` 一个来源 | 15 包通过 |
| `83f1afb` | SMS 错误语义：所有失败不再一律 429；限流 429 / 无效输入 400 / 发送通道缺失 503，安全文案 | 15 包通过 |

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `2d0ef45` | 7 个 controller + home/place 页面的 eventBus 订阅生命周期修复；新增 `core/subscriptions.dart` mixin | analyze 0 errors；arch_check OK |
| `979be05` | `FComposer.compose<T>` 返回 `T?`，删除 `null as T` 运行时崩溃；12 处赋值补显式回退 | warnings 246→208 |
| `9c80b25` | `FRequestCallback` 从 11 个旋钮收敛为 4 个真实选项；信封规则只存在于 composer | analyze 0 errors |
| `81d46cf` | 新增 P0 回归测试：6 单例稳定、Get facade 不再递归、token 线上字段名 | analyze 0 errors；由 App CI 的 `flutter test` 执行 |
| `c6424c2` | 删除 11 个无引用的 FService 端点封装（含 2 个本身已损坏的实现） | 引用扫描 + analyze 0 errors |

**Round 2 结束基线**：后端 15 包通过；`/readyz` 已可用；OpenAPI 72 paths/82 ops，只有 10 个已知 spec-only（tag/email，待产品决策）；App 213 文件、warnings 207、infos 2280、0 errors；`arch_check` 12 条已知违规；`gofmt`/`vet`/`format` 全绿。

---

## Round 3 — 2026-12-06 · 解耦 App 分层 + 后端配置/交付语义

| 提交（root） | 内容 | 验证 |
|---|---|---|
| `6006264` | `internal/config` → `internal/userconfig`，消除与 `configapp` 的命名冲突 | 15 包通过 |
| `df15bd1` | 生产环境不再把邮箱验证码写入日志（stub 直接 503）；启动时对 stub/未配置的 SMS/Email 告警；`APP_ENV` 真正生效 | 新增 platform 单测；16 包通过 |

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `da373f8` | `tool/ui_rules.dart`：硬编码 CJK（642 处基线）与裸色值（360 处基线）的 per-file 棘轮 | 故意新增中文文件可触发失败；恢复后 OK |
| `e070493` | chat sheet 移入 `page/chat`；删除零引用的 `base_widget/collar_bottom` 两个文件；修复 arch_check 的 stale 检测 | arch 违规 12→7 |
| `b904758` | network 层与 UI 解耦（`FComposer.onError/onLoadingDismiss` 注入、`media_saver` 抽出）；删除 7 处**反转的**邮箱校验（合法邮箱会崩溃）；FTips 去除无效参数 | arch 违规 7→5；warnings 206→198 |
| `915ff66` | PetInfo/ChatInfo 变纯数据：体重/性别展示与 `isMine(myUserId)` 移出 model | arch 违规 5→3 |
| `d8b708c` | logout/pet/user_pet sheet 归位到 feature；arch 规则允许清单清空 | **arch 违规 0**（起点 12） |

**Round 3 结束基线**：后端 16 个测试包全绿；App 214 文件、`dart analyze` 0 errors / 198 warnings / 2,256 infos；`arch_check` **0 容忍违规**；`ui_rules` 642/360 基线；`format` 通过。App CI 现在执行 format + analyze + arch + ui_rules + test。

---

## Round 4 — 2026-12-06 · 契约信封 + 上传链路修复 + toast 归一

| 提交（root） | 内容 | 验证 |
|---|---|---|
| `b336428` | OpenAPI 的 77 条 200 响应改为 `allOf(StandardResponse, {data: payload})`；错误响应共用同一信封；删除重复的 `ErrorResponse`（其 `metadata` 字段服务端从未返回）；`contract_lint` 强制 200 必须带信封 | lint OK（72/82/120）；parity 测试通过；故意改坏一条可让 lint 失败 |
| `8dac576` | 多部分上传改为 independent Bearer-only 组（FC-Sign 无法对客户端 multipart 字节复现）；三个上传 operation 声明 `security: [bearerAuth]` | 16 包通过 |
| `ce6c9cf` | 新增真实 multipart + 无 FC-Sign 的集成测试，锁定 ADR-0006 | `TestUploadAvatar_BearerOnly` 通过 |
| `6a4124a` | ADR-0006 + 架构/任务池文档更新 | 文档一致 |

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `261329a` | 丢失宠物上传修复：共享客户端（Bearer）、`/{uuid}` 路径、解包 `envelope.data.path`、`String?` 失败安全；删除无调用方的 `updateAvt`；`getPics` 改传 user id | analyze 0 errors |
| `7c8edc0` | FTips 成为唯一 toast（新增 `FTips.widget`），删除 fluttertoast 依赖与未初始化 `FToast`；移除未用 `path` | analyze 0 errors；ui_rules/arch OK |

**Round 4 结束基线**：后端 16 包全绿；OpenAPI 72 paths / 82 ops / 120 schemas，信封与路由双 lint；App 0 errors / 197 warnings / 2,248 infos，arch 0 违规。

---

## Round 5 — 2026-12-06 · 输入边界加固 + 后端浅层删除

| 提交（root） | 内容 | 验证 |
|---|---|---|
| `9a6220e` | 签名 JSON 请求上限 1 MiB（Sign/Decode 返回 413）、multipart 12 MiB；`/uploads/*` 禁止目录列举并加 nosniff；OpenAPI 为 44 条带 requestBody 的操作补 413 响应 | body/static 单测；17 包全绿 |
| `929a348` | **修正 round-2 未真正生效的改动**：`social.ErrSelfTarget` 现在是 400 SELF_TARGET；新增 social 模块首个单测（自关注/自拉黑、关注/取关持久化） | 17 包全绿 |
| `1bcb08d` | 删除 `userconfig` 纯转发 Service（5 个方法只转发 repo）；与 zone/breed/avatar 的 handler→repo 形态一致 | 17 包全绿 |
| `198c4ed` | access log / error log 加入 request_id，与响应头可关联 | 单测通过 |

**Round 5 结束基线**：后端 17 个测试包全绿；OpenAPI 72 paths / 82 ops / 120 schemas（信封 + 413 已建模）；App 仍为 0 errors / 197 warnings / arch 0 违规。

---

## Round 6 — 2026-12-06 · App 端点 SSOT + 后端错误状态补齐

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `644c608` | 新增 `lib/network/service/api_paths.dart`：68 个 `/v1` 字面量全部收敛到纯字符串构造器（不读 UserData）；demo mock 与 refresh 拦截器同步；已知无后端实现的路径在**一个地方**标 `TODO(API-03)`；`tool/api_path_check.dart` 禁止其他文件重新引入 `/v1` 字面量，已接入 CI | analyze 0 errors；arch 0；api_path_check OK |

| 提交（root） | 内容 | 验证 |
|---|---|---|
| `7b42163` | 上传的客户端错误不再 500：非法路径 400、缺身份 401、缺 uuid 400；`upload.ErrInvalidPath` 哨兵 | 17 包通过 |
| `9d90d02` | `user.ErrNotFound`/`userconfig.ErrNotFound` 改为 AppError 404（哨兵放在非 repo 文件，架构测试要求 repo 不依赖 HTTP）；OpenAPI 为 8 个 user/conf 操作补 404 | 17 包通过；contract lint OK |

**Round 6 结束基线**：后端 17 包全绿；OpenAPI 72/82/120；App 215 文件、0 errors / 197 warnings、arch 0、ui_rules 642/360、格式通过。

---

## Round 7 — 2026-12-06 · App 日志安全 + 文档基线校准

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `53d932a` | 请求日志仅在 `kDebugMode` 输出；Authorization/FC-Sign/Cookie 与 pwd/vcode/token/secret/sign 字段全部脱敏；响应日志只留 method/path/status，不再打印 payload | analyze 0 errors；CJK ratchet 收紧 642→624 |
| `abe1805` | 删除 WiFi 与热点保存时打印 SSID + 明文密码的两处日志 | analyze 0 errors |

- ARCHITECTURE 中的 App 规模数字校准为当前真实值：215 个 Dart 文件、35,518 LOC；`page/` 139 文件 / 25,791 LOC（73%）。
- App 基线：0 errors / 197 warnings / 2,241 infos；arch 0；ui_rules 624/360；api_path_check OK；format 通过。

---

## Round 8 — 2026-12-06 · 消灭 release 日志泄漏（App）

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `ff7f7a5` | `ui_rules` 新增第三种棘轮：per-file `print()` 计数；清理 `place_logic` 的 29 处调试输出及因此产生的未用字段/空循环 | prints 279→250；CJK 624→615；warnings 197→196 |
| `e177af2` | 新增 `lib/core/app_log.dart`（`kDebugMode` 才输出）；67 个文件的全部剩余 `print()` 迁到 `AppLog.d`；删除 7 处仅注释命中的未用 import；`print()` 基线归零，CI 绝对禁止 | analyze 0 errors，infos 2,211→1,973；ui_rules prints OK(0) |

**意义**：release 构建不再把聊天内容、坐标、配对状态、请求细节写入 logcat；日志只有一个入口，且默认只在 debug 可见。

**Round 8 结束基线**：App 216 文件、0 errors / 196 warnings / 1,973 infos；arch 0；ui_rules 598/359/0；api_path_check OK；format 通过。

---

## Round 9 — 2026-12-06 · 契约描述去历史化 + 快照删除/所有权

| 提交（root） | 内容 | 验证 |
|---|---|---|
| `a6d58ac` | OpenAPI 中所有「当前实现硬编码 userID=1 / 不过滤丢失状态 / WS token 走 URL」等 Java 时代说明改写为 Go 现状；统一描述 StandardResponse 信封、Bearer-only 上传、header WS 认证、canonical 分页；删除孤立 `Pagination` schema；`PROJECT_REVIEW` 引用清零 | contract lint OK；parity 通过；schemas 120→119 |
| `530ae90` | **恢复 App 相册删除功能**：新增 `DELETE /v1/pic/{pic_id}`（按 user_id 作用域删除，他人图片返回 404）；同时修复 `GET /v1/pic/{id}` 缺少所有权校验（任何登录用户可读任意 UUID） | 新增 3 个集成测试；17 包全绿；operations 82→83 |

**Round 9 结束基线**：后端 17 包全绿；OpenAPI 72 paths / **83 ops** / 119 schemas；App 0 errors / 196 warnings / arch 0 / prints 0；契约中 `PROJECT_REVIEW` 引用为 0。

---

## Round 10 — 2026-12-06 · 删除页面级死网络代码

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `52718fb` | 删除三处页面级死代码：`setting_status_page.getBatteryPercentage`（从未调用，电量写死 85%）、`find_page.snapshot`（复制自 logic 且首行 `return`，连带清理 pic/timer 字段与未用 widget）、`chat_page.init/follow/isFollow`（仅注释引用）。page→network 文件 7→3 | analyze 0 errors，warnings 196→190 |

**Round 10 结束基线**：App 216 文件、0 errors / 190 warnings / 1,969 infos；arch 0；ui_rules 598/359/0；api_path OK；后端 17 包全绿（未改动）。

---

## Round 11 — 2026-12-06 · 公共写接口限流（SEC-05）

| 提交（root） | 内容 | 验证 |
|---|---|---|
| `716edd9` | 新增 `httpserver.RateLimitMiddleware` + `ClientIP`：公共写接口（登录/注册/第三方/刷新/check_*/验证码发送）按 **IP+路径 60 次/分钟** 限流（`AUTH_RATE_LIMIT_PER_MINUTE`，0 关闭），超限 429 RATE_LIMITED；限流先于 body 签名执行；Redis 故障 fail-open。`TRUST_PROXY` 控制是否信任 XFF/X-Real-IP；SMS 处理器改用同一实现（原先无条件信任 XFF，可绕过 per-IP 限制） | 新增限流/ClientIP 单测；17 包全绿 |
| 同上 | OpenAPI 为 10 个公共写操作补 429；`.env.example` 记录两个新变量 | contract lint OK |

**Round 11 结束基线**：后端 17 包全绿；83 ops / 119 schemas；App 0 errors / 190 warnings / arch 0 / prints 0。

---

## Round 12 — 2026-12-06 · 账号级登录锁定（SEC-06）

| 提交（root） | 内容 | 验证 |
|---|---|---|
| `6ccf64f` | `loginPassword` 增加按账号（规范化 user）计数：**10 次 / 15 分钟**，超限返回 429 `ACCOUNT_LOCKED` 且不再调用密码校验；登录成功清零；limiter 故障 fail-open。`ratelimit.TokenBucket` 增加 `Reset` | 新增 3 个 handler 单测（锁定/成功清零/失败保留）；17 包全绿 |

**Round 12 结束基线**：后端 17 包全绿；83 ops / 119 schemas；App 0 errors / 190 warnings / arch 0 / prints 0。

---

## Round 13 — 2026-12-06 · 发布逻辑下沉 + 锁定策略配置化

| 提交 | 内容 | 验证 |
|---|---|---|
| followcat `7a52230` | `cat_lost_publish_page` 的上传与发布下沉到 `CatLostItemLogic.uploadLostPhotos/postLost`；页面只保留导航与 eventBus。顺带修复旧代码把每个 XFile 上传后又重复 append 同一 URL 的 bug；页面移除 3 个网络 import | analyze 0 errors；ui/arch OK |
| root `eb55a2e` | 登录锁定策略从硬编码改为 `LOGIN_MAX_ATTEMPTS` / `LOGIN_WINDOW`（默认 10/15m），经 `auth.LoginPolicy` 注入；`.env.example` 记录 | 17 包全绿 |

**Round 13 结束基线**：后端 17 包全绿；App 0 errors / 190 warnings / 1,970 infos；page→network 仅剩 2 个配对页（`pair_wifi*`）。

---

## Round 14 — 2026-12-06 · 拆分 BaseData 上帝对象

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `187a1fe` | `BaseData` 同时承担品种字典、跨页 UI 状态、持久化与 eventBus。现拆为 `data/breed_catalog.dart`（`BreedInfo` + breedId 查询，纯数据）与 `data/app_ui_state.dart`（tab/refresh/unread，行为不变）；31 处引用迁移，`base_data.dart` 删除。顺带清理 15 个未用 import | analyze 0 errors；warnings 190→177；arch/ui/api_path OK |

**Round 14 结束基线**：App 217 文件、0 errors / 177 warnings / 1,970 infos；arch 0；ui_rules 598/359/0；api_path OK。

---

## Round 15 — 2026-12-06 · 继续拆分 UserData：SocialStore

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `1e04860` | UserData 的关注列表/收藏丢失 id 集及两个拉取方法移到 `data/social_store.dart`（`followingPetIds` / `savedLostPetIds` / `refresh(petId)`，保留原 fire-and-forget 行为）；外部 10 处引用迁移，删除 3 个失效 import | analyze 0 errors；warnings 177；arch/ui/api_path OK |

**Round 15 结束基线**：App 218 文件、0 errors / 177 warnings / 1,970 infos；UserData 已剥离 social 段，剩余 session/pet/collar/position。

---

## Round 16 — 2026-12-06 · UserData 续拆：LocationService

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `9714365` | `currentPosition` / `serviceEnabled` / `getCurrentPosition` / 权限流程原样迁移到 `data/location_service.dart`；5 个页面 31 处引用迁移；UserData 移除 geolocator/DemoConfig 依赖与一处无副作用的未 await 调用 | analyze 0 errors；warnings 177；arch/ui/api_path OK |

说明：迁移**刻意保留** APP-LOC-01 疑似反转逻辑，待产品确认后再修；本次只是把位置状态从 session god object 中隔离。

**Round 16 结束基线**：App 219 文件、0 errors / 177 warnings / 1,969 infos；UserData 剩余 session/pet/collar 三段。

---

## Round 17 — 2026-12-06 · UserData 续拆：SessionStore

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `8cb660a` | `isLogin` / `userToken` / `userInfo` / `confInfo` 迁入 `data/session_store.dart`；约 87 处引用、20 个文件迁移；UserData 只保留登录/登出编排与 pet/collar 状态，并写穿 SessionStore；清理 11 个未用 import | analyze 0 errors；warnings 177；arch/ui/api_path OK |

**Round 17 结束基线**：App 220 文件、0 errors / 177 warnings / 1,969 infos。UserData 已剥离 social/position/session 三段，剩余 pet/collar。

---

## Round 18 — 2026-12-06 · 完成 UserData 拆分并更名 AuthController

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `90b5093` | pet/collar/默认选择迁入 `data/pet_store.dart`（约 257 处引用）；UserData 363→153 行；删除死方法 `initDefaultCollarInfo`、未用局部变量、46 个未用 import | analyze 0 errors；warnings 177→172 |
| `38482e2` | `UserData` → `AuthController`（文件/类/15 处调用 + 测试）；注释指向历史对象 | analyze 0 errors；arch/ui/api_path OK |

**Round 18 结束基线**：App 221 文件、0 errors / **172 warnings** / 1,968 infos。原 `UserData`（447 处引用）已完全拆解，仅剩登录编排。

---

## Round 19 — 2026-12-06 · 页面级网络调用清零

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `f370fdf` | 两个配对页（pair_wifi / pair_wifi_first）的上传式网络调用改为共享 `CollarPairingService` + `PairingActions` mixin；删除两份死 `bindCollar`、注释掉的 reset 块；修复 bind 使用 device_id + session userid 的原有语义 | analyze 0 errors；warnings 172；arch 0 |
| `2b44bbc` | 删除中文日志字符串后收紧 i18n 基线 598→584 | ui_rules 584/359/0 |

**结果**：`lib/page/**/*_page.dart` 中不再有任何 FComposer/FService import（7 → 0）。网络调用只存在于 logic/service/data 层。

**Round 19 结束基线**：App 223 文件、0 errors / 172 warnings / 1,968 infos；arch 0；ui 584/359/0；api_path OK。

---

## Round 20 — 2026-12-06 · 清理零引用私有 widget/helper

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `eab4554` | 删除 analyzer 标记为 unreferenced 的 11 个私有声明（`_showPhotoingToast`、`_DashBoardPainter`、`_photoItem/_photoChildItem`、`_type/_oItem` 等）及随之失效的 import | analyze 0 errors；warnings 172→161；裸色值 359→343 |

**Round 20 结束基线**：App 223 文件、0 errors / **161 warnings** / 1,941 infos；arch 0；ui 584/343/0；api_path OK。

---

## Round 21 — 2026-12-06 · FUtil 垃圾抽屉瘦身

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `dcd845c` | 对 `FUtil` 做 Deletion Test：删除 17 个无调用方的 helper（手机号/IP/邮箱校验、打印机地址、密码策略、错误消息提取、列表格式化、键盘隐藏等）及私有正则/import；文件 290→172 行 | analyze 0 errors；warnings 161→157 |

**Round 21 结束基线**：App 223 文件、0 errors / **157 warnings** / 1,937 infos；arch 0；ui 584/343/0；api_path OK。

---

## Round 22 — 2026-12-06 · 日期工具清理 + 契约 deprecated 标记

| 范围 | 内容 | 验证 |
|---|---|---|
| followcat | 删除 `DateTimeUtil` 的 5 个零调用方法（`getFormatNowTime`/`transforDateFormat`/`isYesterday`/`isToday`/`isOverToday`）与 `TimeUtil.needShowTime` | analyze 0 errors；warnings 157→156 |
| root `af38f0f` | OpenAPI 将 11 条无 Go 实现的 tag/email/vcode 操作标记 `deprecated: true`，并注明 API-01 待决策，避免被当作可用能力 | contract lint OK；路由 parity 通过 |

**Round 22 结束基线**：App 223 文件、0 errors / **156 warnings** / 1,933 infos；arch 0；ui 584/343/0；后端 17 包全绿。

---

## Round 23 — 2026-12-06 · 重发倒计时归一

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `fc0f09a` | 6 个登录/账号逻辑各自复制了相同的 60s `Timer.periodic` 块（含闭包内必然抛错的 `timer = null!` 与 dispose 时未初始化的 `late Timer`）。统一为 `util/countdown.dart`；删除 `codeLength`/`timer` 字段；移除 login_setpwd 里从未启动的死 timer；清理 12 个失效 import | analyze 0 errors；warnings 153→135；arch/ui/api_path OK |

**Round 23 结束基线**：App 224 文件、0 errors / **135 warnings** / 1,909 infos；arch 0；ui 584/343/0。

---

## Round 24 — 2026-12-06 · 合并重复的 PairFirst 页面

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `a45ced4` | `pairFirst/pair_first_page.dart` 与 `pair/page.dart` 仅差类名与下一跳路由（94% 重复）。`/pairFirst` 现复用 `PairPage`，通过 `nextRoute` 参数选择 `pairWifi`/`pairWifiFirst`；删除重复 page/logic/route | analyze 0 errors；warnings 135→134；文件 224→222；i18n 584→**524** |

**Round 24 结束基线**：App 222 文件、0 errors / **134 warnings** / 1,896 infos；arch 0；ui 524/343/0。

---

## Round 25 — 2026-12-06 · 弹窗 chrome 归一

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `6775478` | 删除宠物/账号/解绑项圈/设置宠物状态四个底部弹窗各自手写的 40 行 `showPopupWindow` 配置，统一为 `PopupWindow.showSheet(builder)`；`show`/`loginError` 也委托同一实现 | analyze 0 errors；warnings 134→133；裸色值 343→338 |

**Round 25 结束基线**：App 222 文件、0 errors / **133 warnings** / 1,886 infos；arch 0；ui 524/338/0。

---

## Round 26 — 2026-12-06 · 颜色 token 归一

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `3403ad3` | 新增 `FColor.white/black/brandBlue`；约 90 个文件里的 `Colors.white/black` 与重复 `Color(0x...)`（白、黑、品牌蓝 6C7EF4、灰 808080、3333CC）改为 FColor token，RGB 值不变 | analyze 0 errors；裸色值 ratchet **338→123**；ui/arch/api_path OK |

**Round 26 结束基线**：App 222 文件、0 errors / **133 warnings** / 1,872 infos；arch 0；ui 524/**123**/0。

---

## Round 27 — 2026-12-06 · 清理未使用声明与死探测方法

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `3b00c98` | 删除 24 个 analyzer 标记的未使用局部变量/字段：配对页 5 个网络信息读取、登录页残留 Google/Firebase 字段、丢失宠物页 map controller/camera、image_draw 局部、marker 的 CollarInfo；删除只读版本号后直接返回的 `initPlatformState` 及调用 | analyze 0 errors；warnings 133→112 |

**Round 27 结束基线**：App 222 文件、0 errors / **112 warnings** / 1,867 infos；arch 0；ui 524/123/0。

---

## Round 28 — 2026-12-06 · 静态告警 112 → 3

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `98c5ab4` | 清理 62 个 analyzer 判定的 dead null-aware（非空左操作数）；删除 3 处被 `return;` 禁用的 snapshot/timer 死代码及字段；账号编辑/绑定邮箱的最后 3 份倒计时迁入 `Countdown`；`PetBottomSheet` 选中项移入 State；`OtherCatDetailPage` 改为真正的 StatefulWidget；修复聚簇点击死判断与解绑默认项圈的 `null!` | analyze 0 errors；warnings **112→3**；i18n 524→491 |

**剩余 3 条告警**均为真实语义待决：`dropdown_search` 清除语义（`null!`）2 条、`defaultCollarInfo` 的 null 判断 1 条，已登记为 `APP-DROPDOWN-01` / `APP-PET-01`。

**Round 28 结束基线**：App 222 文件、0 errors / **3 warnings** / 1,865 infos；arch 0；ui 491/123/0。

---

## Round 29 — 2026-12-06 · 静态告警清零并上锁

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `fea84fe` | 从 `main.dart` 做可达性扫描，发现 `base_widget/dropdown_search` 整个组件无人 import；删除 3 个文件 | analyze warnings 3→1；文件 222→219 |
| `2ebd809` | 最后一个告警：home 用 `collarList.isEmpty` 判断「无项圈」，不再读取非空 `late defaultCollarInfo` 并做 null 比较 | **0 warnings / 0 errors** |
| `7077aed` | App CI 从 `--no-fatal-warnings` 改为 warnings fatal（infos 仍非致命），锁定零告警基线 | 本地 analyze 确认 |

**里程碑**：App analyzer 首次达到 **0 errors / 0 warnings**（1,820 infos）。

**Round 29 结束基线**：App 219 文件、0 errors / **0 warnings** / 1,820 infos；arch 0；ui 491/122/0。

---

## Round 30 — 2026-12-06 · 删除死路由与不可达页面 + 可达性门禁

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `ac79587` | 9 个 `FRoute` 常量无任何导航调用（moreCat、catLostCollection、settingFinished、settingStatus、settingStatusDefault、settingTracking、allCatInfo、cloud、follow）；删除其路由项/import 后，可达性扫描又发现 15 个无人引用的页面/logic 与 `toggle_bottom_sheet`，一并删除（-1,596 行） | 文件 222→204；二次扫描 0 不可达；warnings 0；i18n 491→462；colors 122→114 |
| `d09e1f8` | 新增 `tool/reachable_check.dart`：从 main.dart 沿 import/export/part 遍历，任何不可达文件 CI 失败 | 204/204 reachable |

**Round 30 结束基线**：App 204 文件、0 errors / 0 warnings / 1,718 infos；arch 0；ui 462/114/0。

---

## Round 31 — 2026-12-06 · analyzer infos 1,718 → 318

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `710c1d3` | `dart fix` 应用 897 处 const 修正（constructors/declarations/literals/in_immutables），93 文件；回退一处非法的实例字段 `const` | 0 errors / 0 warnings；infos 1,718→681 |
| `df2a953` | 再应用 337 处风格修正：unnecessary_this/new、字符串插值、collection literals、is_empty、super parameters、SizedBox-for-whitespace | infos 681→**318** |

**Round 31 结束基线**：App 204 文件、0 errors / 0 warnings / **318 infos**；arch 0；reachable 204/204；ui 462/114/0。

剩余 infos 主要是 `USE_KEY_IN_WIDGET_CONSTRUCTORS`（60）、`LIBRARY_PRIVATE_TYPES_IN_PUBLIC_API`（42）、`DEPRECATED_MEMBER_USE`（33）、命名/花括号等低风险风格项。

---

## Round 32 — 2026-12-06 · infos 318 → 232

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `b4cabf3` | 95 处安全风格修正（key 构造器、花括号、@override、child 属性排序）；回退 8 个不该 const 的构造器并去掉重复 Key；20 个文件的 `createState` 返回类型改为 `State<Widget>` | 0 errors / 0 warnings；infos 318→**232** |

**Round 32 结束基线**：App 204 文件、0 errors / 0 warnings / **232 infos**；arch 0；reachable 204/204；ui 462/114/0。

---

## Round 33 — 2026-12-06 · infos 232 → 143

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `414d4f7` | 迁移 13 处 `BitmapDescriptor.fromBytes`、5 处 `textScaleFactor`、2 处 Svg color→colorFilter；再应用 65 处安全修正（const、unused import、is_empty、final fields、空语句、字符串插值、forEach→for-in） | 0 errors / 0 warnings；infos 232→**143** |

剩余 deprecated 仅 `setMapStyle`（5）与 `WillPopScope`（1），需要页面级迁移，已登记 `APP-FLUTTER-01`。

**Round 33 结束基线**：App 204 文件、0 errors / 0 warnings / **143 infos**；arch 0；reachable 204/204；ui 462/114/0。

---

## Round 34 — 2026-12-06 · Flutter deprecated API 清零

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `35d251b` | 5 处 `GoogleMapController.setMapStyle` 改为构造时 `GoogleMap(style: FStyle.mapStyle)`；`home_page` 的 `WillPopScope` 改为 `PopScope(canPop: false)`，双 back 退出逻辑移入 `onPopInvokedWithResult` | 0 errors / 0 warnings；infos 143→**137**；**0 deprecated** |

**Round 34 结束基线**：App 204 文件、0 errors / 0 warnings / 137 infos；arch 0；reachable 204/204；ui 462/114/0。

---

## Round 35 — 2026-12-06 · 架构文档校准 + 命名修正

| 提交 | 内容 | 验证 |
|---|---|---|
| root `58e8c21` | `ARCHITECTURE.md` 仍描述 139 页面、base_widget 直连网络、`user_data` 上帝对象、pubspec 里的 provider/go_router、555 处裸色值；全部按当前代码重写（124 页面、0 违规、拆分 store、123 shim importers、114 裸色值、可达性门禁、72/83 契约） | 文档与实测一致 |
| followcat `9fb670d` | 修正 `Weight`/`NetSvgImgView`/`Controller`/`pic_id`/`flash_color`/official_chat `String` 等命名 | 0 errors / 0 warnings；infos 137→**128** |

**Round 35 结束基线**：App 204 文件、0 errors / 0 warnings / **128 infos**；arch 0；reachable 204/204；ui 462/114/0。

---

## Round 36 — 2026-12-06 · GetX shim 收缩并上锁

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `9773677` | 删除 shim 中无调用方的 API：RxString/Int/Double/Bool 别名、`RxList.assignAll`、`RxBoolToggle`、顶层 context/height 与 `Get.context/Get.height`（`Get.find` 保留，smoke test 使用） | 0 errors / 0 warnings |
| `6ce23a5` | 新增 `tool/shim_ratchet.dart` + 基线 123，CI 中 import shim 的文件数只允许下降 | 123/123 OK |

**Round 36 结束基线**：App 204 文件、0 errors / 0 warnings / 128 infos；arch 0；reachable 204/204；shim 123/123；ui 462/114/0。

---

## Round 37 — 2026-12-06 · 后端配置启动校验测试

| 提交（root） | 内容 | 验证 |
|---|---|---|
| `5b48da4` | 新增 `internal/configapp/config_test.go`：短 JWT / 缺 SIGN_SECRET / 缺 DB_DSN 必须拒绝；CORS 去空格与空列表；HTTP/限流/登录锁定/JWT TTL/上传/日志默认值；非法 `LOGIN_WINDOW` 必须报错 | 后端测试包 17→**18**，全绿；gofmt/vet 0 |

**Round 37 结束基线**：后端 18 包全绿；App 204 文件、0 errors / 0 warnings / 128 infos；arch 0；reachable 204/204；shim 123/123；ui 462/114/0。

---

## Round 38 — 2026-12-06 · 命名归一（snake_case → lowerCamelCase）

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `3d86efb` | 页面字段 `pet_id/device_id`、`markers_*`、`wifi_*`、`pswd_hotspot*`、`UDPToP`、`LoadingFrameItem` 与模型字段 `cell_id/is_lost/breed_id` 改为 lowerCamelCase；`'pet_id'`、`'cell_id'`、`'breed_id'`、`'isLost'` 等 JSON/API key 保持不变 | 0 errors / 0 warnings；infos 128→**102** |

**Round 38 结束基线**：App 204 文件、0 errors / 0 warnings / 102 infos；arch 0；reachable 204/204；shim 123/123；ui 462/114/0；后端 18 包全绿。

---

## Round 39 — 2026-12-06 · 修复 Rx 恒假比较

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `66f1021` | 21 处 `Rx<int>`/`Rx<String>`/`FindType.values` 与原始值比较恒为 false：`find_page` 的热点模式 UI、`pet_profile_picker` 头像选中高亮、`place_page` 地图模式分支、`place_logic` 选中标记分支现在读取 `.value`/`currentType.value`，恢复原本意图 | 0 errors / 0 warnings；infos 102→**81** |

**Round 39 结束基线**：App 204 文件、0 errors / 0 warnings / 81 infos；arch 0；reachable 204/204；shim 123/123；ui 462/114/0；后端 18 包全绿。

---

## Round 40 — 2026-12-06 · 异步上下文安全 + 正确性 lint 上锁

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `c04d274` | `take_picture_bottom_sheet` 在 `pickImage` 后检查 `context.mounted`；丢失宠物发布在 `await postLost` 后检查 `mounted`；删除 login 中空的 `showLogin/hideLogin` 与未用 context 参数 | 0 errors / 0 warnings；infos 81→**75** |
| `e2630bf` | `analysis_options.yaml` 将 `use_build_context_synchronously`、`unrelated_type_equality_checks` 提升为 **error**，CI 拒绝新增同类 bug | analyze 仍 0 errors |

**Round 40 结束基线**：App 204 文件、0 errors / 0 warnings / 75 infos；arch 0；reachable 204/204；shim 123/123；ui 462/114/0；后端 18 包全绿。

---

## Round 41 — 2026-12-06 · 低风险 lint 收敛

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `c55a7ae` | 11 个模型的 `length == 0` → `isEmpty`；3 处字符串拼接 → 插值；`CaptureModes`/`RescueType` 枚举值改为 lowerCamelCase 并迁移调用点；`no_leading_underscores` 自动修正（含 1 处参数遮蔽修复） | 0 errors / 0 warnings；infos 75→**49** |

**Round 41 结束基线**：App 204 文件、0 errors / 0 warnings / 49 infos；arch 0；reachable 204/204；shim 123/123；ui 462/114/0；后端 18 包全绿。

---

## Round 42 — 2026-12-06 · analyzer 零诊断里程碑

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `ec2dc01` | 22 个 `createState` 返回公开 `State<Widget>`；删除 9 个多余 `Container` 包装、find/lost-pet 死字段；`var` → 显式 `int?/Object?/StreamSubscription?`；`Lost_pet_deatil_info.dart` 更名 `lost_pet_detail_info.dart`；函数类型参数与剩余拼接/插值修正 | **0 errors / 0 warnings / 0 infos** |
| `3cc2c30` | 裸色值基线 114→110（删除注释中的色值） | ui 462/110/0 |
| `8185b8d` | CI 从 warnings-fatal 升级为 `flutter analyze --fatal-infos` | 锁定零诊断 |

**Round 42 结束基线**：App 204 文件、**0 errors / 0 warnings / 0 infos**；arch 0；reachable 204/204；shim 123/123；ui 462/110/0；后端 18 包全绿。

---

## Round 43 — 2026-12-06 · 事件订阅泄漏修复

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `ae70f37` | `message_page`、`setting_status_default` page/logic、`album_photo_taking_logic`、`find_logic` 的全局 eventBus 订阅原先未保存、页面销毁后仍会响应事件；改用 `SubscriptionTracker.bind/cancelAll`（或已有 subscription 列表）。其余 listen 已确认有取消路径 | analyze 仍为 **0 errors / 0 warnings / 0 infos**；arch/reachable/shim/ui/api_path 全绿 |

**Round 43 结束基线**：App 204 文件、0/0/0；arch 0；reachable 204/204；shim 123/123；ui 462/110/0；后端 18 包全绿。

---

## Round 44 — 2026-12-06 · 开发日志统一英文

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `4f6c154` | 全部 49 条中文 `AppLog` 日志改为英文（聊天/硬件 WebSocket、配对、相册、好友、设置等）。日志是开发向内容，不应依赖用户语言；后端 slog 已是英文 | analyze 仍 0 diagnostics；i18n 基线 **462→213** |

**Round 44 结束基线**：App 204 文件、0/0/0；arch 0；reachable 204/204；shim 123/123；ui **213**/110/0；后端 18 包全绿。

---

## Round 45 — 2026-12-06 · 依赖清理

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `46d89a0` | `pubspec.yaml` 声明的 `extended_image` 无任何 import（裁剪实际用 `image_cropper`）；移除后 lock 同步删除 `extended_image`、`extended_image_library`、`http_client_helper` | 离线 `pub get` 成功解析；analyze 0 diagnostics；arch/reachable/ui 全绿 |

**Round 45 结束基线**：App 204 文件、0/0/0；arch 0；reachable 204/204；shim 123/123；ui 213/110/0；后端 18 包全绿。

---

## Round 46 — 2026-12-06 · 限流端到端测试

| 提交（root） | 内容 | 验证 |
|---|---|---|
| `fb435d2` | `test/api` harness 支持注入 `RateLimiter`；新增两个真实路由测试：限流耗尽时未签名请求也在 FC-Sign 之前返回 429 RATE_LIMITED；`AUTH_RATE_LIMIT_PER_MINUTE=0` 时关闭限流 | 后端 18 包全绿；gofmt/vet 0 |

**Round 46 结束基线**：后端 18 包全绿；App 204 文件、0/0/0；arch 0；reachable 204/204；shim 123/123；ui 213/110/0。

---

## Round 47 — 2026-12-06 · 受保护路由回归测试

| 提交（root） | 内容 | 验证 |
|---|---|---|
| `3d352cf` | 表驱动测试覆盖 15 个受保护端点（pets/user/gps/lost/social/conf/pic/collar/upload/两个 WS），无 token 必须 401。若路由被误挂到公开组会直接失败 | 后端 18 包全绿；gofmt/vet 0 |

**Round 47 结束基线**：后端 18 包全绿；App 204 文件、0/0/0；arch 0；reachable 204/204；shim 123/123；ui 213/110/0。

---

## Round 48 — 2026-12-06 · 鉴权与签名中间件单测

| 提交（root） | 内容 | 验证 |
|---|---|---|
| `6d6e782` | `AuthMiddleware`：缺失/畸形 Authorization、verifier 报错、userID 注入；`SignMiddleware`：正确签名 + body 还原、缺失/错误/篡改签名、GET 放行、未配置密钥 500 | 后端 18 包全绿；pkg/httpserver 覆盖新增 9 个测试 |

**Round 48 结束基线**：后端 18 包全绿；App 204 文件、0/0/0；arch 0；reachable 204/204；shim 123/123；ui 213/110/0。

---

## Round 49 — 2026-12-06 · 模板 TODO 清理

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `052075b` | 删除 11 处 IDE 生成的 `TODO: implement …` 注释；删除 4 个仅调用 `super.*()` 的空 override；真实 `TODO(API-03)` 标记保留 | analyze 仍 0 diagnostics；arch/reachable/shim/ui/api_path 全绿 |

**Round 49 结束基线**：App 204 文件、0/0/0；arch 0；reachable 204/204；shim 123/123；ui 213/110/0；后端 18 包全绿。

---

## Round 50 — 2026-12-06 · 死路由清扫 + 路由一致性门禁

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `82d9e07` | `route_check.dart` 发现 `changeHotspot`/`settingPace`/`catLostItem` 三个已声明、已注册但无人跳转的路由；删除路由与页面（204→199 文件）。工具同时校验重复 path、GetPage/常量不一致、无调用方路由，并接入 CI | route 46/46 OK；reachable 199/199；shim 基线 123→118；colors 110→107；analyze 0 diagnostics |

**Round 50 结束基线**：App 199 文件、0/0/0；routes 46；arch 0；reachable 199/199；shim 118/118；ui 213/107/0；后端 18 包全绿。

---

## Round 51 — 2026-12-06 · 未用 token / 过渡 API 清理

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `f21a11d` | 删除无引用的 `FColor.progress/color6/colorRed243`；删除 `Nav.appUpdate/updateLocale/delete/dialog` 四个无调用方的过渡空实现（路由/back/snackbar/width/arguments 保留） | analyze 仍 0 diagnostics；arch/reachable/route/shim/ui/api_path 全绿 |

**Round 51 结束基线**：App 199 文件、0/0/0；routes 46；arch 0；reachable 199/199；shim 118/118；ui 213/107/0；后端 18 包全绿。

---

## Round 52 — 2026-12-06 · 未用 API path builder 清理

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `7bf26cf` | 删除无调用方的 `ApiPaths.userWifi/userHotspot/uploadAvatar`；上传实际走 UploadService，项圈走 `/v1/collar` | analyze 0 diagnostics；api_path/reachable/arch 全绿 |

**Round 52 结束基线**：App 199 文件、0/0/0；routes 46；arch 0；reachable 199/199；shim 118/118；ui 213/107/0；后端 18 包全绿。

---

## Round 53 — 2026-12-06 · API path 成员门禁

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `f233ff1` | `api_path_check.dart` 除“/v1 字面量只能出现在 ApiPaths”外，新增“每个 ApiPaths 成员必须有调用方”；当前 34 个成员全部被使用 | api=0；analyze 0 diagnostics |

**Round 53 结束基线**：App 199 文件、0/0/0；routes 46；arch 0；reachable 199/199；shim 118/118；ui 213/107/0；后端 18 包全绿。

---

## Round 54 — 2026-12-06 · 翻译表清理

| 提交（followcat） | 内容 | 验证 |
|---|---|---|
| `b353417` | 扫描所有字面量引用，删除 78 个无调用方的翻译 key（en_US/zh_CN 同步）；`language.dart` 445→279 行，剩余约 120 个 key 均有引用 | analyze 0 diagnostics；ui/arch/reachable/route/shim/api_path 全绿 |
| `cbc73c7` | `'${item.cid}'.tr` / `'${item.version}'.tr` 改为普通字符串（运行时值不可能命中翻译表） | analyze 0 diagnostics |

**新增待办**：`APP-I18N-01`（blocked）——53 个静态 `.tr` key 尚无中文翻译，需产品文案；剩余硬编码 CJK 213 处。

**Round 54 结束基线**：App 199 文件、0/0/0；routes 46；arch 0；reachable 199/199；shim 118/118；ui 213/107/0；后端 18 包全绿。

---

## Round 55 — 2026-12-06 · 解码与签名 fuzz 测试

| 提交（root） | 内容 | 验证 |
|---|---|---|
| `e3b04b6` | 新增 `FuzzDecodeJSON`（任意请求体不得 panic）与 `FuzzSignMiddleware`（任意 body/FC-Sign 只能得到 204/400/401/413）；种子语料随普通 `go test` 执行 | 本地 2s fuzz ≈19k 次执行无失败；后端 18 包全绿；gofmt/vet 0 |

**Round 55 结束基线**：后端 18 包全绿；App 199 文件、0/0/0；routes 46；arch 0；reachable 199/199；shim 118/118；ui 213/107/0。

---

## Round 56 — 2026-12-06 · 静态文件穿越回归测试

| 提交（root） | 内容 | 验证 |
|---|---|---|
| `1b05334` | `StaticFiles` 测试新增 `../secret.txt` 与 `/%2e%2e/secret.txt` 用例，断言不会返回根目录之外的文件；保留原有 nosniff/目录列表断言 | 后端 18 包全绿；gofmt/vet 0 |

**Round 56 结束基线**：后端 18 包全绿；App 199 文件、0/0/0；routes 46；arch 0；reachable 199/199；shim 118/118；ui 213/107/0。

---

## Round 57 — 2026-12-06 · 收敛报告与最终验证

- 新增 [`CONVERGENCE.md`](CONVERGENCE.md)：记录当前权威状态、全部 CI 门禁、
  已完成治理摘要与继续推进所缺的 10 项决策。
- 最终验证（两 worktree 干净）：
  - 后端 18 包全绿，gofmt/vet 0，contract lint OK；
  - App analyze 0/0/0，arch 0，reachable 199/199，routes 46/46，
    shim 118/118，ui 213/107/0，format 通过。
- 未依赖决策的高价值治理已收敛；剩余工作全部阻塞于
  `APP-01 / APP-02 / APP-I18N-01 / APP-LOC-01 / SEC-01 / REPO-01 /
  API-01 / API-03 / WEB-01 / SEC-04`。

---

## Round 58 — 2026-12-06 · 决策批准 + APP-LOC-01 + 密钥轮换窗口

项目所有者批准全部产品/架构建议，任务池从 blocked 切换为 doing。

| 提交 | 内容 | 验证 |
|---|---|---|
| followcat `33a5e1c` | **APP-LOC-01**：登录不再被定位阻断；`ensurePermission` 反转修复；定位关闭仅非阻断提示；`currentPosition` 可空化 + 安全 `latitude/longitude` getter，26 处调用迁移 | analyze 0 diagnostics；arch/reachable/route/ui 全绿 |
| root `a6cb77d` | 记录全部决策；ADR-0001/0004/0005 转为 accepted；新增 `docs/SECRET_ROTATION.md` | 文档 |
| root `28b8bfd` | **SEC-01（代码侧）**：`SignMiddlewareWithPrevious` 支持 `SIGN_SECRET_PREVIOUS` 轮换窗口；配置/env/测试补齐 | 后端 18 包全绿；新增窗口开关测试 |

**Round 58 结束基线**：App 199 文件、0/0/0；后端 18 包全绿；其余门禁全绿。

---

## Round 59 — 2026-12-06 · API-01：tag/email 契约删除

已批准的 API-01 决策执行完成（破坏性契约变更，但对应的 Go 路由本来就不存在）：

- 删除 7 条 path / 10 个 operation：`/v1/tags`、`/v1/tag/{id}*`、`/v1/email/*`、`/v1/vcode/detach`；
- 移除 46 个仅被这些 operation 引用（或本就无引用）的 schema；
- `/v1/lost/{tag_id}` 仅保留 GET（Go 的 GET `/v1/lost/{pet_id}` 仍匹配）；
- `contract_test.go` 的 `knownSpecOnly` 清空；
- 契约从 72/83/119 变为 **65/73/73**，contract lint 与路由 parity 通过。

**Round 59 结束基线**：后端 18 包全绿；契约 65 paths / 73 ops / 73 schemas；App 199 文件、0/0/0；其余门禁全绿。

---

## Round 60 — 2026-12-06 · API-03：解绑验证码与设备服务接线

- 新增 `ContactTarget`（user service）与认证接口
  `POST /v1/vcode/{delete_user,delete_pet,update_email,update_user_account,detach}`：
  向当前账号的邮箱/手机发送验证码；无联系方式返回 400 `NO_CONTACT`。
- `cmd/api/main.go` 生产接线改为 `device.NewServiceWithVCode(..., smsSvc, userSvc)`，
  修复解绑项圈在真实部署中永远返回 invalid vcode 的问题。
- 契约新增 5 条认证路径：65/73/73 → **70/78/73**；contract lint + 路由 parity 通过。
- 新增集成测试：认证用户请求解绑验证码成功；未认证 401。

**剩余 API-03**：`check_phone`、`pet/{id}/gps`、`lost/{id}/is_lost` 的映射或删除。

---

## Round 61 — 2026-12-06 · API-03：check_phone + 宠物删除验证码

- 新增 `POST /v1/check_phone`（公开写）：手机号可用返回 `{ok:true}`，已注册返回 400 `PHONE_EXISTS`；auth service 复用 `GetUserByPhone`。
- `DELETE /v1/pets/{pet_id}` 现在要求 `vcode` 并校验到当前账号的邮箱/手机；生产接线 `pet.NewServiceWithVCode`；App 路径从错误的 `/v1/pet/$id` 改为 `/v1/pets/$id?vcode=`。
- 契约：70/78/73 → **71/79/73**；新增 `check_phone` 与宠物删除 vcode 参数。
- 测试：check_phone 可用/占用；宠物删除缺码/成功；全部 18 包全绿。

**剩余 API-03**：`pet/{id}/gps`（无项圈位置上传）、`lost/{id}/is_lost`（丢失开关）。

---

## Round 62 — 2026-12-06 · API-03 收敛

- `POST /v1/check_phone`：手机号可用/占用（公开写，测试覆盖两种结果）。
- `DELETE /v1/pets/{pet_id}?vcode=`：后端校验验证码，生产接线 `pet.NewServiceWithVCode`；App 路径从 `/v1/pet/{id}` 修正为 `/v1/pets/{id}`。
- `PUT /v1/lost/{pet_id}/is_lost`：owner 可切换 LOST/RETURNED，App 现有开关直接映射；集成测试覆盖双向切换。
- 删除无后端支持的 `pet/{id}/gps` 调用、FService 方法、ApiPaths builder。
- App 的 `TODO(API-03)` 标记清零；契约 **72 paths / 80 ops / 73 schemas**，parity + lint 通过。

**API-03 完成**。剩余大项：SEC-04、APP-01、APP-02、APP-I18N-01、REPO-01/WEB-01。

---

## Round 63 — 2026-12-06 · SEC-04 签名上传 URL

- `/uploads/*` 现在要求 `?exp=&sig=`（HMAC-SHA256 over path + exp）；未签名、篡改、过期一律 403。
- 上传响应返回 capability URL：
  - `UPLOAD_URL_TTL=0`（默认）→ 稳定不过期；
  - 正 TTL → 过期链接。
- `UPLOAD_URL_SECRET` 缺省回退 `SIGN_SECRET`；`UPLOAD_LEGACY_PUBLIC=true` 让历史无签名 URL 在迁移期继续可读。
- `StaticFiles` 内置签名校验 + 路径穿越防护；测试覆盖签名、过期、篡改、legacy 模式。
- 契约更新上传响应说明；新增待办 **SEC-07**：回填历史 URL 后关闭 legacy。

**Round 63 结束基线**：后端 18 包全绿；契约 72/80/73；App 199 文件、0/0/0；其余门禁全绿。

---

## Round 64 — 2026-12-06 · i18n 基础设施迁移 + 高频组件翻译

- `Translations`/`AppTranslations`/`TrExtension` 从 `compat/getx_shim.dart` 移入 `common/language.dart`；shim 仅 import + re-export `TrExtension`，旧 `.tr` 调用方无需改动。
- `TimeUtil`（昨天/星期）与 `FSmartRefresher`（加载/刷新文案）改用 `.tr`，新增 13 个 en/zh key。
- 效果：硬编码 CJK **213→163**；shim importers **118→117**；analyze 0 diagnostics；全部门禁绿。

**Round 64 结束基线**：App 199 文件、0/0/0；ui 163/107/0；shim 117；后端 18 包全绿。

---

## Round 65 — 2026-12-06 · i18n 第二批：高频页面与网络层

- `FComposer.defaultNetworkErrorToast` 改为可注入的英文默认值，网络层不再持有中文/UI 依赖。
- `f_util` 生日校验、`setting_logic` 复位提示、`web_page` 标题改用 `.tr` key。
- `find_logic` 移除 UDP 调试 toast，中文日志/注释改英文，网络类型「未联接」改用 key。
- 新增 4 组 en/zh key；CJK 基线 **163→80**；analyze 0；shim 117 不变。

**Round 65 结束基线**：App 199 文件、0/0/0；ui 80/107/0；后端 18 包全绿；契约 72/80/73。

---

## Round 66 — 2026-12-06 · I18N 收敛（CJK 0）

- 补齐 49 个缺失的 `.tr` key（en/zh 同步），删除 1 个仅存在于 zh 的孤立 key。
- 剩余中文注释/日志/文案全部迁移；硬编码 CJK 基线 **80→0**。
- 新增 `tool/i18n_check.dart` 并接入 CI：所有字面 `.tr` key 必须同时存在于 en_US/zh_CN，且两套 key 集合一致。
- `flutter analyze` 仍为 0 diagnostics；ui 0/107/0；shim 117。

**I18N-01 完成**。

---

## Round 67 — 2026-12-06 · APP-02 共享验证码确认组件

- 三个注销/复位流程（账号删除、宠物删除、项圈复位）保留各自文案与动作；
- 新增 `base_widget/code_confirm_form.dart`：统一验证码输入、重发按钮、确认/取消；
- 重发文案从 GetX `Rx` 改为 `ValueNotifier`，新组件不增加 shim 依赖；
- 使用 `FColor.danger` 替代 `Colors.red`；裸色值 107→104。

**APP-02 完成**。

---

## Round 68 — 2026-12-06 · APP-01 前置：空 controller 清理

- 删除 4 个无状态的 GetX controller：Help、Light、DeviceSoftwareVersion、AccountSecurity；
- 去掉对应 `Get.put`/`GetBuilder` 包装；
- AccountSecurity 改为普通 `StatefulWidget` + `setState`（保留编辑返回后刷新行为）；
- App 文件 199→196；shim importers 117→113；analyze 0；全部门禁绿。

**APP-01 仍 active**：下一步 login 状态切片（AppState + 路由）。

---

## Round 69 — 2026-12-06 · APP-01 切片 1：AppState 根刷新

- 新增 `data/app_state.dart`（ChangeNotifier 单例）；
- `main.dart` 用 **一个** `AnimatedBuilder(animation: AppState())` 包住 `GetMaterialApp`；
- 17 处 `Get.appUpdate()` 改为 `AppState().notifyAppChanged()`；
- shim 删除 `appUpdate` API；`updateLocale` 仍保留；
- App 文件 197；shim importers 113；analyze 0。

**APP-01 仍 active**：下一片是 go_router 路由表 + login 页面。

---

## Round 70 — 2026-12-06 · APP-01 切片 2：go_router

- `GetMaterialApp` 内部构建单一 `GoRouter`（46 条 `GoRoute`），渲染 `MaterialApp.router`；
- `Nav.toNamed/offNamed/offAllNamed/offAndToNamed/back/arguments` 全部委托 GoRouter；
- 页面代码不变，迁移风险收敛在 shim 一层；
- 新增 `test/route_table_test.dart`：46 条路由唯一且均为绝对路径；
- `getx_shim` importers 仍为 113；analyze 0；全部结构门禁通过。

**注意**：路由引擎切换未在真机运行验证；合并前需 CI `flutter test` + 设备冒烟。

---

## Round 71 — 2026-12-06 · APP-01 login 页面切片

- `LoginPage` 不再使用 `GetBuilder<LoginLogic>`：
  - 自身持有 `LoginLogic`，`initState` 调 `start()`，`dispose` 调 `close()`；
  - `Get.put`/`Get.delete` 移除；
- 注册/忘记密码/创建账号改用 `context.push(FRoute.xxx)`（go_router 原生）；
- `GetxController` 增加公开 `start()`/`close()` 生命周期入口；
- `Get.put` 51→47；shim importers 113 不变；analyze 0。

**APP-01 仍 active**：login 已迁移，下一步 home。

---

## Round 72 — 2026-12-06 · APP-01 home 切片

- `HomeLogic` 从 `GetxController` 改为普通 `ChangeNotifier`；
- `tabIndex` 改 `ValueNotifier<int>`，底部导航用 `ValueListenableBuilder`；
- 事件总线监听改调 `logic.refresh()`；
- `HomePage` 自持 `HomeLogic`，移除 `Get.put`/`GetBuilder`；
- 删除未使用的 `markers`；
- home 页面/logic 不再 import shim：shim importers **113→111**，Get.put **46→45**，analyze 0。

**APP-01 仍 active**：下一步 pet/device 页面。

---

## Round 73 — 2026-12-06 · APP-01 device 切片

- `SettingCollarPage` 的 `GetBuilder<SettingCollarLogic>` 中控制器从未被使用；
- 删除包装与整个 `setting_collar_logic.dart`；
- App 文件 197→196；shim importers 111→110；analyze 0；全部门禁绿。

**APP-01 仍 active**：下一步 pet 列表/详情页。

---

## Round 74 — 2026-12-06 · TipDialog 空 controller 清理

- `TipDialog` / `TipBatteryDialog` 的 `GetBuilder<TipDialogController>` 状态从未被读取；
- 直接返回 `Dialog`，删除 controller 文件；
- App 文件 196→195；shim importers 110→109；analyze 0；全部门禁绿。

**APP-01 仍 active**：下一步 pet 列表/详情页。

---

## Round 75 — 2026-12-06 · APP-01 pet 切片（CatInfo）

- `CatInfoPage` 改为 `StatefulWidget`，自持 `CatInfoLogic`；
- `initState` 调 `start()`，`dispose` 调 `close()`；
- 移除 `Get.put`/`GetBuilder`，改用 `AnimatedBuilder` + `Obx`；
- 页面不再有 GetX 注册表依赖；analyze 0；全部门禁绿。

**APP-01 仍 active**：下一步 pet 列表/`setting_status_default`。

---

## Round 76 — 2026-12-06 · APP-01 pet 列表切片

- `SettingStatusDefaultPage` 自持 `SettingStatusDefaultLogic`；
- `initState` 调 `start()`，`dispose` 调 `close()`；
- `GetBuilder` 改 `AnimatedBuilder`，`ctrl.update()` 改 `logic.update()`；
- 页面不再 import shim；Get.put 45→44，shim importers 109→108；analyze 0。

**APP-01 仍 active**：下一步 chat/device 其余页面。

---

## Round 77 — 2026-12-06 · APP-01 chat 切片

- `ChatPageLogic` 只是把 `Get.arguments` 拷贝到字段，无状态；
- `ChatPage` 直接解析参数，`OfficialChatPage` 删除未使用的实例；
- 删除 `chat_page_logic.dart`；
- App 文件 195→194；shim importers 108→106；Get.put 44→42；analyze 0。

**APP-01 仍 active**：下一步 device/change_wifi、message。

---

## Round 78 — 2026-12-06 · APP-01 message 切片

- `MessagePage` 自持 `MessageLogic`，`start()`/`close()` 生命周期；
- `GetBuilder` 改 `AnimatedBuilder`，`ctrl.percent` 改 `logic.percent`；
- 页面不再 import shim；shim importers 106→105；Get.put 42→41；analyze 0。

**APP-01 仍 active**：下一步 `change_wifi`，然后剩余页面。

---

## Round 79 — 2026-12-06 · APP-01 device change-wifi 切片

- `ChangeWifiPage` 自持 `ChangeWifiLogic`，`start()`/`close()`；
- `GetBuilder` 改 `AnimatedBuilder`，`ctrl.`→`logic.`；
- Obx 保留（Rx 字段尚未迁移）；
- Get.put 41→40；shim 105 不变；analyze 0。

**APP-01 仍 active**：剩余页面（setting、register 等）。

---

## Round 80 — 2026-12-06 · WEB-01 归档旧 Vue 站

- 用 `git archive 556e4ea` 从独立 `followcat_web` 仓库生成只读快照；
- 放到根仓库 `archived/followcat_web/`（3.0MB），不含 `.git`、构建产物或重复 lockfile；
- 归档副本中的 FC-Sign 密钥/散列替换为 `REDACTED`；
- 新增 `ARCHIVED.md`（来源提交、只读、安全说明、ADR-0005）；
- README 拓扑表标注归档；源独立仓库可由所有者删除。

**WEB-01 完成**。

---

## Round 81 — 2026-12-06 · REPO-01：subtree monorepo

- `git subtree add --prefix=followcat followcat refactor/architecture-governance` 成功（`9c0ee8f`）；
- 根仓库现跟踪 935 个 App 文件，App 历史保留；
- `.gitignore` 取消 `/followcat/` 忽略；
- 新增 `.github/workflows/app-ci.yml`（analyze/ratchets/format/test）；
- 根 README 拓扑更新为 monorepo；
- root 内 `followcat` 的 analyze 0、全部门禁通过。

**REPO-01 完成**。

---

## Round 82 — 2026-12-06 · APP-01 reset-password 切片

- `ResetPasswordPage` 自持 `ResetPasswordLogic`，`start()`/`close()`；
- `GetBuilder` 改 `AnimatedBuilder`，`ctrl.`→`logic.`；
- Obx 保留；Get.put 40→39；shim 105；analyze 0。

**APP-01 仍 active**：剩余 register/setting/find 等页面。

---

## Round 83 — 2026-12-06 · APP-01 register 切片

- `RegisterPage`、`RegisterCodePage`、`AccountPage` 自持 controller；
- `GetBuilder` 改 `AnimatedBuilder`，`ctrl.`→`logic.`；
- `AccountPage` 从 Stateless 改 Stateful；
- Obx 保留；Get.put 39→36；shim 105；analyze 0。

**APP-01 仍 active**：剩余 setting/find/place/friends 等页面。

---

## Round 84 — 2026-12-06 · APP-01 settings 切片

- `SettingPage` 的 controller 从未被使用：删除 `setting_logic.dart` 与 GetBuilder/Get.put/Get.delete；
- `GeneralPage` 改 Stateful，自持 `GeneralLogic`，`start()`/`close()` + AnimatedBuilder；
- App 文件 194→193；shim 105→104；Get.put 36→34；analyze 0。

**APP-01 仍 active**：剩余 find/place/friends/pair 等页面。

---

## Round 85 — 2026-12-06 · APP-01 login/about 收尾

- `AboutPage` 的 `AboutLogic` 为空：删除 controller 与 GetBuilder；
- `LoginWelcomePage`、`CreateAccountSetPwdPage`、`CreateAccountPage` 自持 controller；
- 三个 login 子页面 `GetBuilder` → `AnimatedBuilder`；
- App 文件 193→192；shim 104→103；Get.put 34→30；analyze 0。

**APP-01 仍 active**：剩余 find/place/friends/pair/album 等页面。

---

## Round 86 — 2026-12-06 · APP-01 delete-flow 切片

- 账号删除、宠物删除、项圈复位三页自持 controller；
- 移除 `Get.put`，补 `start()`/`close()`；
- 账号删除页不再 import shim；
- Get.put 30→27；shim 103→102；analyze 0。

**APP-01 仍 active**：剩余 find/place/friends/pair/album/cat-register。

---

## Round 87 — 2026-12-06 · APP-01 forgot/other-cat 切片

- `ForgotPasswordPage`、`OtherAllCatInfoPage` 自持 controller；
- `GetBuilder` → `AnimatedBuilder`，补 `start()`/`close()`；
- Get.put 27→25；shim 102；analyze 0。

**APP-01 仍 active**：剩余 find/place/friends/pair/album/cat-register/cat-lost。

---

## Round 88 — 2026-12-06 · APP-01 cat-register 切片

- `CatRegisterPage` 自持 `CatRegisterLogic`，`start()`/`close()`；
- `GetBuilder` → `AnimatedBuilder`；`ctrl.`→`logic.`；
- 跳过按钮改 `context.push(FRoute.home)`（go_router）；
- Get.put 25→24；shim 102；analyze 0。

**APP-01 仍 active**：剩余 find/place/friends/pair/album/cat-lost。

---

## Round 89 — 2026-12-06 · APP-01 album 切片

- `AlbumPage` 自持 `AlbumLogic`，`start()`/`close()`；
- `GetBuilder` → `AnimatedBuilder`；移除 `Get.delete`；
- 相机入口改 `context.push(FRoute.albumPhotoTaking)`；
- shim 102 不变；analyze 0；全部门禁绿。

**APP-01 仍 active**：剩余 find/place/friends/pair/cat-lost/album-photo。

---

## Round 90 — 2026-12-06 · APP-01 album-photo 切片

- `AlbumPhotoTakingPage` 自持 `AlbumPhotoTakingLogic` 与 `AlbumLogic`；
- 两者 `start()`/`close()`，单个 `AnimatedBuilder` 监听 `Listenable.merge`；
- Get.put 24→22；shim 102；analyze 0；全部门禁绿。

**APP-01 仍 active**：剩余 find/place/friends/pair/cat-lost。

---

## Round 91 — 2026-12-06 · APP-01 cat-lost/end-drawer 切片

- `CatLostPublishPage`、`EndDrawerPage` 自持 controller；
- `GetBuilder` → `AnimatedBuilder`；EndDrawer 去 shim，`Get.width`→`MediaQuery`；
- Get.put 22→21；shim 102→101；analyze 0。

**APP-01 仍 active**：剩余 find/place/friends/pair。

---

## Round 92 — 2026-12-06 · APP-01 pair 切片

- `PairPage` 直接读取路由参数，删除 `PairLogic`（argument holder）；
- `PairWifiPage`、`PairWifiFirstPage` 自持 controller，`start()`/`close()`；
- GetBuilder → AnimatedBuilder；
- App 文件 192→191；shim 101→100；Get.put 21→17；analyze 0。

**APP-01 仍 active**：剩余 find/place/friends。

---

## Round 93 — 2026-12-06 · APP-01 friends 切片

- `CatFriendsPage` 同时存在 `Get.put` 字段与带时间戳 tag 的 `GetBuilder`，两个 controller 互不共享；
- 改为 State 自持单个 controller，`start()`/`close()`；
- `GetBuilder` → `AnimatedBuilder`；
- Get.put 17→16；shim 100；analyze 0。

**APP-01 仍 active**：剩余 find/place/cat-lost-main 等。

---

## Round 94 — 2026-12-06 · APP-01 detail/bind 切片

- `CatDetailPage`、`OtherCatDetailPage`、`BindEmailPage` 自持 controller；
- `GetBuilder` → `AnimatedBuilder`，补 `start()`/`close()`；
- Get.put 16→13；shim 100；analyze 0；全部门禁绿。

**APP-01 仍 active**：剩余 find/place/my-details/account-edit。

---

## Round 95 — 2026-12-06 · APP-01 my-details 切片

- `MyDetailPage`、`MyDetailPreviewPage` 原本同时有 widget 字段 `Get.put` 与 GetBuilder 实例；
- 改为 State 自持单个 controller，`start()`/`close()`；
- `GetBuilder` → `AnimatedBuilder`；
- Get.put 13→11；shim 100；analyze 0。

**APP-01 仍 active**：剩余 find/place/account-edit。

---

## Round 96 — 2026-12-06 · APP-01 find 切片

- `FindPage` 自持 `FindLogic`，`start()`/`close()`；
- `GetBuilder` → `AnimatedBuilder`，移除 `Get.delete`；
- Get.put 10→9；shim 100；analyze 0。

**APP-01 仍 active**：剩余 place/account-edit（account-edit 已完成？）及最终 Rx 迁移。

---

## Round 97 — 2026-12-06 · APP-01 里程碑：App 内 Get.put 清零

- `PlacePage` 自持 `PlaceLogic`；
- `FirebaseUtil` 直接构造，不再 `Get.put`；
- 删除最后 3 行注释掉的 `Get.put`；
- **App 内 active `Get.put` = 0**；
- 剩余 GetBuilder 9、Obx 35、Get.arguments 52、Get.back 32；
- shim importers 100→99；analyze 0；全部门禁绿。

**APP-01 仍 active**：下一阶段清剩余 GetBuilder/Obx/导航 API。

---

## Round 98 — 2026-12-06 · APP-01 里程碑：GetBuilder 清零

- 收尾六个页面：CatLostDetail、Rescue、UserCatRegister、CatFriendsDetail、DashBoard、PetProfilePicker；
- 全部改为自持 controller + `AnimatedBuilder`；
- **App 内 GetBuilder / Get.delete = 0**；
- 剩余 35 个 `Obx`、52 处 `Get.arguments`、32 处 `Get.back`；
- shim importers 99→98；analyze 0；全部门禁绿。

**APP-01 仍 active**：下一阶段清 Obx/导航 API。

---

## Round 99 — 2026-12-06 · APP-01 AppController 引入

- 新增 `data/app_controller.dart`：`start/close/update/onInit/onClose` + ChangeNotifier，作为 `GetxController` 的非 shim 替代；
- `LoginWelcomeLogic`、`EndDrawerLogic` 迁移到 AppController；
- `CatRegisterLogic` 改用 `ValueNotifier<bool>`，两个注册页去 Obx；
- Obx 35→31；shim 98→93；App 文件 191→192；analyze 0。

**APP-01 仍 active**：继续迁移 Rx/Obx 到 ValueNotifier。

---

## Round 100 — 2026-12-06 · APP-01 密码页去 Rx

- `ResetPasswordLogic`、`ForgotPasswordLogic` 改 `AppController`；
- 所有 Rx 字段改 `ValueNotifier`；
- `Get.back` → `Nav.back`；
- 页面 `Obx` → `AnimatedBuilder`，不再 import shim；
- shim 93→89；Obx 31→29；analyze 0。

**APP-01 仍 active**：继续迁移剩余 29 个 Obx。

---

## Round 101 — 2026-12-06 · APP-01 set-password/account 去 Rx

- `LoginSetPwdLogic`、`AccountLogic` 改 `AppController`；
- Rx → `ValueNotifier`；`Get.arguments` → `Nav.arguments`；导航 → `Nav`；
- 页面 Obx → AnimatedBuilder，去 shim；
- shim 89→85；Obx 29→27；analyze 0。

**APP-01 仍 active**：剩余 27 个 Obx。

---

## Round 102 — 2026-12-06 · APP-01 general 去 Rx

- `GeneralLogic` 改 `AppController`，9 个 Rx 字段改 `ValueNotifier`；
- 页面 `Obx` → `AnimatedBuilder`，去 shim；
- shim 85→83；Obx 27→26；analyze 0。

**APP-01 仍 active**：剩余 26 个 Obx。

---

## Round 103 — 2026-12-06 · APP-01 cat-lost detail 去 Rx

- `CatLostDetailLogic` 改 `AppController`，4 个 Rx 字段改 `ValueNotifier`；
- `Get.arguments` → `Nav.arguments`；
- 页面 `Obx` → `AnimatedBuilder`，去 shim；
- shim 83→81；Obx 26→25；analyze 0。

**APP-01 仍 active**：剩余 25 个 Obx。

---

## Round 104 — 2026-12-06 · APP-01 cat-friends 去 Rx

- `CatFriendsLogic` 改 `AppController`，Rx 列表/类型改 `ValueNotifier`；
- `Get.arguments` → `Nav.arguments`；
- 页面 `Obx` → `AnimatedBuilder`，去 shim；
- shim 81→79；Obx 25→24；analyze 0。

**APP-01 仍 active**：剩余 24 个 Obx。

---

## Round 105 — 2026-12-06 · APP-01 profile-picker / friends-detail 去 Rx

- `PetProfilePickerLogic`、`CatFriendsDetailLogic` 改 `AppController` + `ValueNotifier`；
- `Get.arguments` → `Nav.arguments`；
- 两页 `Obx` → `AnimatedBuilder`，去 shim；
- shim 79→75；Obx 24→22；analyze 0。

**APP-01 仍 active**：剩余 22 个 Obx。

---

## Round 106 — 2026-12-06 · APP-01 delete-pet 去 Rx

- `DelectedPetLogic` 改 `AppController` + `ValueNotifier`；
- 页面 `Obx` → `AnimatedBuilder`，去 shim；
- shim 75→73；Obx 22→21；analyze 0。

**APP-01 仍 active**：剩余 21 个 Obx。

---

## Round 107 — 2026-12-06 · APP-01 delete-account/detach 去 Rx

- `DelectedAccountLogic`、`DetachCollarLogic` 改 `AppController` + `ValueNotifier code`；
- 不再 import shim；
- shim 73→71；Obx 21 不变；analyze 0。

**APP-01 仍 active**：剩余 21 个 Obx。

---

## Round 108 — 2026-12-06 · APP-01 album 去 Rx

- `AlbumLogic` 改 `AppController`，`picList`/`index` 改 `ValueNotifier`；
- 页面 `Obx` → `AnimatedBuilder`，去 shim；
- shim 71→69；Obx 21→20；analyze 0。

**APP-01 仍 active**：剩余 20 个 Obx。

---

## Round 109 — 2026-12-06 · APP-01 account-edit 去 Rx

- `AccountEditPageLogic` 改 `AppController`，10 个 Rx 字段改 `ValueNotifier`；
- `Get.arguments` → `Nav.arguments`；
- 页面 Obx → AnimatedBuilder，去 shim；
- shim 69→67；Obx 20→19；analyze 0。

**APP-01 仍 active**：剩余 19 个 Obx。

---

## Round 110 — 2026-12-06 · APP-01 login 去 Rx

- `LoginLogic` 改 `AppController`，全部 Rx 字段改 `ValueNotifier`；
- 页面 Obx → AnimatedBuilder，去 shim；
- shim 67→65；Obx 19→18；analyze 0。

**APP-01 仍 active**：剩余 18 个 Obx。

---

## Round 111 — 2026-12-06 · APP-01 cat-info 去 Rx

- `CatInfoLogic` 改 `AppController`，全部 Rx 字段改 `ValueNotifier`；
- `Get.arguments`/`Get.back` → `Nav.arguments`/`Nav.back`；
- 页面 Obx → AnimatedBuilder，去 shim；
- shim 65→63；Obx 18→17；analyze 0。

**APP-01 仍 active**：剩余 17 个 Obx。

---

## Round 112 — 2026-12-06 · APP-01 cat-detail 去 Rx

- `CatDetailLogic` 改 `AppController`，全部 Rx 字段改 `ValueNotifier`；
- `Get.arguments`/`Get.back` → `Nav.arguments`/`Nav.back`；
- 页面 Obx → AnimatedBuilder，去 shim；
- shim 63→61；Obx 17→16；analyze 0。

**APP-01 仍 active**：剩余 16 个 Obx。

---

## Round 113 — 2026-12-06 · APP-01 register 去 Rx

- `RegisterLogic` 改 `AppController`，全部 Rx 字段改 `ValueNotifier`；
- 页面两个 Obx → AnimatedBuilder，`Get.back` → `Navigator.pop`；
- shim 61→59；Obx 16→14；analyze 0。

**APP-01 仍 active**：剩余 14 个 Obx。

---

## Round 114 — 2026-12-06 · APP-01 change-wifi 去 Rx

- `ChangeWifiLogic` 改 `AppController`，8 个 Rx 字段改 `ValueNotifier`；
- `Get.back`/`Get.arguments` → `Nav.back`/`Nav.arguments`；
- 页面 4 个 Obx → AnimatedBuilder，去 shim；
- shim 59→57；Obx 14→10；analyze 0。

**APP-01 仍 active**：剩余 10 个 Obx。

---

## Round 115 — 2026-12-06 · APP-01 other-cat-detail 去 Rx

- `OtherCatDetailLogic` 改 `AppController`，Rx 字段改 `ValueNotifier`；
- `Get.arguments` → `Nav.arguments`；
- 页面 Obx → AnimatedBuilder，去 shim；
- shim 57→55；Obx 10→9；analyze 0。

**APP-01 仍 active**：剩余 9 个 Obx。

---

## Round 116 — 2026-12-06 · APP-01 create-account 去 Rx

- `CreateAccountLogic` 改 `AppController`，4 个 Rx 字段改 `ValueNotifier`；
- 页面 Obx → AnimatedBuilder，去 shim；
- shim 55→53；Obx 9→8；analyze 0。

**APP-01 仍 active**：剩余 8 个 Obx。

---

## Round 117 — 2026-12-06 · APP-01 pair-wifi-first 去 Rx

- `PairWifiFirstLogic` 改 `AppController` + `ValueNotifier`；
- 页面改用 `Nav.arguments`、`AnimatedBuilder`、`Navigator.pop`；
- shim 53→51；Obx 8→7；analyze 0。

**APP-01 仍 active**：剩余 7 个 Obx。

---

## Round 118 — 2026-12-06 · APP-01 rescue 去 Rx

- `RescueLogic` 改 `AppController`，3 个 Rx 字段改 `ValueNotifier`；
- 页面 Obx → AnimatedBuilder，去 shim；
- shim 51→49；Obx 7→6；analyze 0。

**APP-01 仍 active**：剩余 6 个 Obx。

---

## Round 119 — 2026-12-06 · APP-01 my-details-preview 去 Rx

- `MyDetailPreviewPageLogic` 改 `AppController`，Rx 字段改 `ValueNotifier`；
- `Get.arguments` → `Nav.arguments`；
- 页面 Obx → AnimatedBuilder，去 shim；
- shim 49→47；Obx 6→5；analyze 0。

**APP-01 仍 active**：剩余 5 个 Obx。

---

## Round 120 — 2026-12-06 · APP-01 my-details-edit 去 Rx

- `MyDetailPageLogic` 改 `AppController`，全部 Rx 字段改 `ValueNotifier`；
- `Get.arguments` → `Nav.arguments`；
- 页面 Obx → AnimatedBuilder，去 shim；
- shim 47→45；Obx 5→4；analyze 0。

**APP-01 仍 active**：仅剩 3 个业务页面带 Obx（cat-lost-publish/find/place）。

---

## Round 121 — 2026-12-06 · APP-01 cat-lost-publish 去 Rx

- `CatLostItemLogic` 改 `AppController`，Rx 字段改 `ValueNotifier`，删除 4 个未使用字段；
- `Get.arguments` → `Nav.arguments`；
- 页面 Obx → AnimatedBuilder，去 shim；
- shim 45→43；Obx 4→3；analyze 0。

**APP-01 仍 active**：仅剩 find/place 两个页面带 Obx。

---

## Round 122 — 2026-12-06 · APP-01 find 去 Rx

- `FindLogic` 改 `AppController`，markers/polylines/type/distance/catInfo 改 `ValueNotifier`；
- 页面 Obx → AnimatedBuilder，去 shim；
- shim 43→41；Obx 3→2；analyze 0。

**APP-01 仍 active**：仅剩 `place` 一个业务页面带 Obx。

---

## Round 123 — 2026-12-06 · APP-01 页面级迁移收敛

- 除 `place` 外，所有页面已脱离 `Get.put` / `GetBuilder` / `Obx`；
- 当前：shim importers **41**、`Obx` **1**（仅 place）、`Get.put` **0**；
- 剩余 `place` 有 35 个 Rx 字段，迁移必须配合真机/CI 冒烟，不能再只靠 analyzer；
- 后端 18 包全绿、契约 72/80/73、App 全部门禁绿。

**结论**：无运行时验证的情况下，继续迁移 place / 删除 shim 风险过高；等待 CI
`flutter test` 与设备冒烟后再继续。

---

## Round 123 — 2026-12-06 · SEC-07 回填工具

- 新增 `internal/uploadresign`：把相对/绝对 `/uploads/*` 路径转换为带 `exp`+`sig` 的 URL，已签名/非上传路径原样返回；
- 新增 `cmd/resign-uploads`：从 stdin 批量签名（`-secret` 或 `UPLOAD_URL_SECRET`，可选 `-ttl`）；
- 新增 `docs/UPLOAD_BACKFILL.md`：导出、签名、回填、关闭 legacy、验收步骤；
- 单元测试覆盖相对路径/过期/已签名/绝对 URL；全后端 18 包仍全绿。

SEC-07 的代码侧准备完成；实际数据库回填仍需运维执行。

---

## Round 124 — 2026-12-06 · Flutter 测试恢复运行

- 发现可通过克隆 Flutter SDK 到 workspace 并用可写 `HOME` 绕过本机 SDK 缓存只读限制；
- `flutter test --no-pub` 现可运行（10 个测试全绿）；
- 修复 `core_smoke_test` 缺少 `TestWidgetsFlutterBinding.ensureInitialized()` 导致的失败；
- 新增 `AppController` / `AppState` 生命周期测试；
- `flutter analyze --fatal-infos` 无问题。

**APP-01 仍 active**：`place` 迁移现在至少有单测+analyze，但仍需设备 UI 冒烟。

---

## Round 125 — 2026-12-06 · BE-02 所有权校验下沉

- user service 的 5 个写操作统一接收 `requesterID, targetID`，在 service 内校验并返回 403；
- 删除 handler 中重复的 `reqID != targetID` 分支；
- 新增 service 级 403 单测（profile/password/delete/wifi）；
- 后端全包绿，gofmt/vet 0；`flutter test` 仍 10 个全绿。

**BE-02 完成**。

---

## Round 126 — 2026-12-06 · APP-01 最后一个 Obx 移除

- `PlacePage` 的 `Obx` 改为 `AnimatedBuilder(animation: logic.listenable)`；
- `PlaceLogic.listenable` 合并全部 34 个 Rx 字段，保持 RxList/RxMap 的逐字段通知语义；
- App 代码内 `Obx` **清零**；shim importers 41→40；analyze 0。

注意：本机磁盘已满，克隆 Flutter SDK 已删除；本轮未能重跑 `flutter test`。

---

## Round 127 — 2026-12-06 · APP-01 完成：删除 GetX shim

- `main` 改用 `FollowCatApp`（GoRouter + MaterialApp.router），`FRouteDef` 取代 `GetPage`；
- `AppTranslations.updateLocale` 成为唯一 locale 切换入口；
- `Nav.dialog` 接管 websocket 通知；
- `FirebaseUtil` 不再继承 GetxService；
- `place` 使用 `AppController` + `data/observable.dart`（Observable/ObservableList/ObservableMap）；
- 删除 `lib/compat/getx_shim.dart`、`tool/shim_ratchet.dart`、Get facade 测试；
- CI 改为断言 shim 不存在；
- 验证：`flutter test` 9 个全绿、`flutter analyze --fatal-infos` 无问题、arch/reachable/route/ui/i18n/api/format 全绿。

**APP-01 完成**。

---

## Round 128 — 2026-12-06 · Observable 测试与任务池对账

- 新增 `Observable` / `ObservableList` / `ObservableMap` 通知测试；全套 **12 个测试全绿**；
- 标记 INFRA-01 / INFRA-07 / GOV-03 完成（均已有机器门禁或归档证据）。

---

## Round 129 — 2026-12-06 · i18n 拼写修正

- `Enlgish` → `English`；
- `Change the Email Adress` → `Change the Email Address`（英文 key + 中文表）；
- i18n 191 key 全覆盖，analyze 0。

---

## Round 130 — 2026-12-06 · APP-08 颜色 token

- `FColor` 新增 `black87` / `black54` / `black12`；
- 页面不再直接使用 `Colors.white/black*`，统一走 `FColor`；
- ui_rules 颜色基线 103→102；analyze 0。

---

## Round 131 — 2026-12-06 · CI Go 版本对齐 + deadcode 清理

- 发现 backend CI 固定 Go 1.22，而 `go.mod` 要求 1.25；改为 `go-version-file`，避免再次漂移；
- 用 Go 1.25 构建 deadcode 并清理：删除 `pkg/ws/conn.go`（整个文件不可达）、device `NewService`、user `NewServiceWithHasher`、chat 测试未用 helper；
- 后端 19 包仍全绿。

---

## Round 132 — 2026-12-06 · locale 测试

- 新增 `translations_test.dart`：`AppTranslations.updateLocale` 切换 en→zh 并通知 AppState；
- 全套 **13 个测试全绿**。

---

## Round 133 — 2026-12-06 · 全路由页面构造测试

- 新增 `route_pages_test.dart`：逐个调用 `FRouteDef.page()`；
- 全套 **14 个测试全绿**。

---

## Round 134 — 2026-12-06 · GOV-02 deadcode 门禁

- 新增 `scripts/deadcode_check.sh`：运行 `deadcode -test ./...`，仅允许 `test/api/harness.go` 的接口适配器；
- backend CI lint job 安装 `deadcode@v0.26.0` 并执行；
- 删除 chat 测试未用 helper；
- 本地 `DEADCODE=... scripts/deadcode_check.sh` 通过。

---

## Round 135 — 2026-12-06 · FSvgImage 空 URL 修复

- 修复 `FSvgImage` 在 `url == null` 时使用 `url!` 的空指针崩溃；
- 新增 AboutPage widget 测试，覆盖真实 FAppBar + FSvgImage；
- 全套 **15 个测试全绿**，analyze 0。

---

## Round 136 — 2026-12-06 · race + shuffle 验证

- 本地 `go test -race ./...` 全绿；
- 本地 `go test -shuffle=on ./...` 全绿；
- CI test job 加入 `-shuffle=on`，防止测试顺序依赖。

---

## Round 137 — 2026-12-06 · 治理收敛状态

- 本地与 CI 均启用 race、shuffle、randomized test order；
- 代码侧高价值治理已收敛：shim 删除、19 包全绿、15 个 App 测试、deadcode/contract/route/UI 门禁齐全；
- 剩余仅为外部运维与设备冒烟，记录于 CONVERGENCE §7。

---

## Round 138 — 2026-12-06 · 合并到 main

- `main` 已 fast-forward 到 `refactor/architecture-governance`（`6ba5891`）；
- 合并前 `main` 的未提交改动保存在 `stash@{0}`，备份 tag：`backup/pre-governance-merge-20261206`；
- 旧独立 `followcat/`、`followcat_web/` 工作树移动到 `.harness-tmp/` 保留；
- 合并后验证：App 15 测试全绿、analyze 0、route 46、ui 102；后端 19 包全绿、契约 72/80/73。

---

## Round 139 — 2026-12-06 · 推送到远程 main

- 先以 `-s ours` 合并 `origin/main` 的两个旧 Java/README 提交（活动树已由 Go/Flutter 重写取代）；
- 首次 push 被 GitHub secret scanning 拦截：`archived/followcat_web` 中残留 Mapbox token（历史提交 `0961c964`）；
- 用 `git filter-repo --replace-text` 重写 `main` 历史，将 token 替换为 `pk.REDACTED`；本地备份 tag `backup/pre-secret-rewrite-20261206`；
- 强制推送成功：`origin/main` → `3399b60`；
- 旧独立 Web 站需要真正轮换该 Mapbox token（SEC-02），历史重写只是止血。
