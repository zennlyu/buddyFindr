# FurTrax 治理任务池

> 唯一权威的任务/决策清单。状态：`todo` | `doing` | `blocked` | `done` | `dropped`。
> 每个任务必须能独立验证、独立提交。完成时把证据写进 `PROGRESS.md`。
> 最后更新：2026-12-06（Round 1）

## P0 — 安全与不可逆事项（需要人或外部操作）

| ID | 状态 | 事项 | 证据 | 下一步 |
|---|---|---|---|---|
| SEC-01 | doing | 轮换 FC-Sign HMAC secret（Java 时代泄漏）并清理 3 个仓库历史 | `followcat/references/API.md`、`webAPI.md`；`followcat_web/src/config/axios.js`；`docs/history/PROJECT_REVIEW_2026-07.md` | **决策：立即轮换**。代码侧 `SIGN_SECRET_PREVIOUS` 双密钥窗口已实现（root `28b8bfd`）；runbook 见 `docs/SECRET_ROTATION.md`；实际密钥轮换与历史重写需仓库管理员执行 |
| SEC-03 | done | `/uploads/*` 访问策略 | `pkg/httpserver/static.go` | **完成证据**：禁止目录列举 + nosniff；SEC-04 签名 URL 已落地；迁移期 `UPLOAD_LEGACY_PUBLIC` 兼容旧无签名 URL |
| SEC-07 | doing | 回填历史上传 URL 并关闭 `UPLOAD_LEGACY_PUBLIC` | 数据库中的旧 `/uploads/...` 无签名 | 已提供 `internal/uploadresign` + `cmd/resign-uploads` 与 `docs/UPLOAD_BACKFILL.md`；实际 DB 更新与开关关闭需运维 |
| SEC-02 | blocked | 轮换 web 端 Mapbox / AMap / FingerprintJS / Google / WeChat 凭据 | `followcat_web` 的 `lostInfo.vue`、`index.html`、`main.js`、`login.vue` | 用户轮换；退役 web 应用后一并失效（ADR-0005） |
| REPO-01 | done | App/Web 与 umbrella 仓库的关系 | 两目录为独立 git repo，未被上层跟踪；上层 CI 无法构建 App | **完成证据**：`git subtree add --prefix=followcat`（`9c0ee8f`），935 个 App 文件纳入根仓库；新增 root `app-ci.yml`；`.gitignore` 取消忽略；Web 已归档 |

## P0 — 契约/产品决策

| ID | 状态 | 事项 | 证据 | 建议 |
|---|---|---|---|---|
| API-01 | done | tag/email 家族从契约删除 | `api/openapi.yaml` | **完成证据**：删除 7 条 path / 10 个 operation 与 46 个孤立 schema；`knownSpecOnly` 清空；65 paths / 73 ops / 73 schemas，contract lint + 路由 parity 通过；保留 `/v1/sn/{tag_id}` 落地跳转 |
| API-02 | done | 线上存在但未记录的路由 | `device/handler.go`、`cmd/api/main.go` | **完成证据**：OpenAPI 已补 `DELETE /v1/collar/{cid}`、`/healthz`、`/readyz`；`/uploads/*` 是静态文件挂载，单列为 SEC-03 |
| SEC-04 | done | 上传文件签名 URL | `/uploads/*` | **完成证据**：`exp`+HMAC-SHA256 校验，未签名/篡改返回 403；新 URL 为 capability URL（TTL=0 稳定，正 TTL 过期）；`UPLOAD_LEGACY_PUBLIC` 迁移开关 |
| SEC-06 | done | 按账号的登录失败锁定 | `internal/auth`、`pkg/ratelimit` | **完成证据**：10 次/15 分钟/账号，超限 429 ACCOUNT_LOCKED，成功登录清零；3 个 handler 单测 |
| SEC-05 | done | 公共写接口缺少尝试限流 | `pkg/httpserver`、`internal/app` | **完成证据**：60/min/IP+path（可配置），429 RATE_LIMITED；代理头仅在 TRUST_PROXY=true 时信任；Redis 故障 fail-open |
| API-03 | done | App-only 路径/缺失能力 | `followcat/lib/network/service/f_service.dart` | **完成证据**：vcode 发码 5 条、`check_phone`、宠物删除 vcode、`PUT /v1/lost/{id}/is_lost` 已实现；无后端支持的 `pet/{id}/gps` 调用与 path 删除；`TODO(API-03)` 清零 |
| APP-01 | doing | Flutter 状态管理终局：shim → 单一 `AppState` + go_router | `provider`/`go_router` 已声明但零引用 | **已批准 ADR-0004**：按 login→home→pet→device→chat 分批迁移。**已做**：4 个空 controller 删除；新增 `AppState`，17 处 `Get.appUpdate` 迁移，shim 不再暴露 appUpdate；shim importers 117→113。**下一步**：页面级迁移（context.go + AppState）。**页面级迁移已完成 190/191 文件**：login 自持 controller + `context.push`；home 改 `ChangeNotifier`；device/tip-dialog 删除空 controller；CatInfoPage/SettingStatusDefaultPage 自持 controller；chat 参数控制器删除；页面级迁移完成：App 内 **Get.put / GetBuilder / Get.delete = 0**；新增 `AppController`，place 已去除最后一个 Obx；App 内 Obx=0；shim importers 113→40 |
| APP-PET-01 | done | `defaultCollarInfo` 的「无默认项圈」表示 | `lib/data/pet_store.dart` | **完成证据**：解绑时使用空 `CollarInfo()` 哨兵替代 `null!`；home 改用 `collarList.isEmpty` 判断，无 `null!`/null 比较残留 |
| APP-FLUTTER-01 | done | Flutter deprecated API 迁移 | `lib/page/place`、`lib/page/find`、`lib/page/home` | **完成证据**：5 处 `setMapStyle` 改为 `GoogleMap.style`，`WillPopScope` 改为 `PopScope`；analyze 无 deprecated 使用 |
| APP-DROPDOWN-01 | done | `dropdown_search` 的 `null!` 清除语义 | `lib/base_widget/dropdown_search` | **完成证据**：该组件从 main 不可达（无任何外部 import），3 个文件整体删除 |
| APP-I18N-01 | done | 翻译覆盖与硬编码 CJK | `lib/common/language.dart` | **完成证据**：`.tr` key 缺失 0；硬编码 CJK **0**；新增 `tool/i18n_check.dart` CI 门禁（en/zh key 一致 + 所有字面 `.tr` 有翻译） |
| APP-LOC-01 | done | 位置权限逻辑反转 | `lib/data/location_service.dart` | **完成证据**：登录改为 best-effort 申请定位、绝不阻塞；定位关闭仅提示不阻断导航；`currentPosition` 改为可空 + 安全 getter；commit `33a5e1c` |
| APP-02 | done | 重复页面去重 | `my_details` 两套、`setting_status_default*` 三套、`pair`≡`pairFirst` | **完成证据**：三个注销/复位流程保留独立文案与动作，共享 `CodeConfirmForm`（验证码输入/重发/确认/取消）；`sendText` 改 `ValueNotifier`，不新增 shim 依赖 |
| WEB-01 | done | `followcat_web` 处置 | 9/18 端点后端已不存在；签名写死 `'666'`；2023 年后无提交 | **完成证据**：`git archive 556e4ea` → `archived/followcat_web/`，密钥 REDACTED，单 lockfile，`ARCHIVED.md`；源仓库可删除 |

## P1 — 后端（可自主执行）

| ID | 状态 | 事项 | 证据 | 完成标准 |
|---|---|---|---|---|
| BE-01 | done | 统一领域错误 → HTTP 映射（目前 4 种形态，未映射的 403/404 会变 500） | `pet/device mapErr`、`lostpet` 内联 if、`user` 内联 2 分支 | 领域错误使用 `httpserver.AppError` 哨兵；`RespondError` 一处映射；新增表驱动测试  **完成证据**：错误哨兵统一为 `*httpserver.AppError`；删除 pet/device/lostpet 的 mapErr 与 user/social/auth 的内联映射；无效验证码从 500 修正为契约允许的 400。 |
| BE-02 | done | 所有权校验下沉到 service | `user/handler.go`、`user/service.go` | **完成证据**：UpdateProfile/UpdatePassword/DeleteAccount/UpdateWifi/UpdateHotspot 统一接收 requesterID/targetID 并在 service 返回 403；handler 重复校验删除；新增 4 个 service 单测 |
| BE-03 | done | 提取唯一 router 组装点 `httpserver.BuildRouter(deps)`；`main` 与 `test/api/harness` 共用 | `main.go:156-198` ≡ `harness.go:180-207` | 删除 harness 的 mount 复制；集成测试覆盖真实组装  **完成证据**：`internal/app.NewRouter` 成为唯一组装点，main 与 test harness 共用。 |
| BE-04 | done | 路由 ↔ OpenAPI 双向 parity 测试（机器强制） | 当前 10 缺失 / 3 未记录 | `go test ./internal/contract` 失败即 CI 红  **完成证据**：`test/api/contract_test.go` 白名单棘轮；新增漂移或白名单过期都会红。 |
| BE-05 | done | 删除 chat/notify 重复的 `Hub`/`Conn` 接口与 4 个 adapter | `chat/service.go` ≡ `notify/service.go`；`main.go` adapters | `Hub`/`Conn` 只存在于 `pkg/ws`；适配器归零  **完成证据**：`pkg/ws.HubAPI` + 类型别名；删除 4 个 adapter。 |
| BE-06 | done | 文件名与内容一致：`chat/repository.go`（实为 service 实现）、`auth/repository.go`（类型/错误/JWT） | — | `git mv` + 包内引用更新，无逻辑变化  **完成证据**：`chat/repository.go → service_impl.go`；`auth/repository.go → types.go`。 |
| BE-07 | done | 统一分页（4 种协议）与时间戳（`TS string` vs int64） | `notify/chat/device/lostpet` | 一个 `Page` 类型 + 一个解析器；契约同步 |
| BE-08 | done | `/healthz` 增加 Postgres/Redis readiness 探针（区分 liveness/readiness） | `main.go` 常量 `{"status":"ok"}` | 依赖不可用时 readiness 503 |
| BE-09 | done | `config` 包改名（用户配置）避免与 `configapp` 混淆；同时统一 zone/breed/avatar 的薄读取模式 | — | 名称不歧义；模式一致 |
| BE-10 | done | 真实 SMS/FCM SDK 接入或明确标注 stub（当前 stub 在真实链路中静默成功） | `platform/aliyun_sms.go`、`internal/notify/fcm.go` | 生产环境启动即报错或以 feature flag 显式禁用 |
| BE-11 | done | `config` 用户不存在返回 500 | `userconfig/errors.go`、OpenAPI `/v1/conf/{userid}` | **完成证据**：AppError 404；契约补 404；user 同步为 404 |

## P1 — App（可自主执行的部分）

| ID | 状态 | 事项 | 证据 | 完成标准 |
|---|---|---|---|---|
| APP-03 | done | 单一 token 写入路径：删除 `FService.addHeader/removeHeader`，只保留 `AuthInterceptor` | `user_data.dart:92,119`；`f_service.dart` | 登录/刷新/登出只经过拦截器；集成测试覆盖 401 刷新  **完成证据**：删除 `FService.addHeader/removeHeader`；logout 清空 session token；refresh 读 snake_case。 |
| APP-04 | done | 网络层失败语义 + 请求下沉 | `f_composer.dart`；页面内请求 | **完成证据**：compose 返回 `T?`、删除 `null as T`、network 不依赖 UI、base_widget/page 内网络 import 均为 0；配对页统一走 `CollarPairingService` + `PairingActions` |
| APP-05 | done | 修复 `UserInfo` 序列化 key 不一致（`wifi` vs `wifis`）并加 round-trip 测试 | `model/user_info.dart` | 测试通过  **完成证据**：`UserInfo.toJson` 的 `wifi` → `wifis`；`UserToken` 兼容 snake_case。 |
| APP-06 | done | 删除 27 个零引用 Dart 文件（约 3500 LOC）与死路由 | `page/place/map.dart` 等 | `dart analyze` 无新增；引用图无入边  **完成证据**：删除 27+6 个零引用文件（约 4.4k LOC）。 |
| APP-07 | done | 清理 pubspec：移除 7 个未用依赖、4 个 codegen 依赖；`blufi_plugin` 固定版本；二选一 toast/storage/carousel | `pubspec.yaml` | `flutter pub get` 通过；无 unused 依赖  **完成证据**：删除 17 个未用依赖，补声明 http/path/path_provider，锁定 blufi_plugin。 |
| APP-08 | doing | 设计系统收敛：裸色值/字号/间距迁到 token；统一 dialog/loading | `f_color.dart` 等 | **已完成**：ui_rules 棘轮；FTips 成为唯一 toast（fluttertoast 已删）。**待做**：dialog/loading 去重与 token 迁移 |
| APP-09 | doing | i18n：CJK 硬编码 + 用户可见拼写错误 | `lib/` | **已完成**：CI 棘轮禁止新增（642 处基线）。**待做**：逐文件迁入 language.dart 并修正拼写 |
| APP-10 | done | 修复 3 处泄漏的 `eventBus` 订阅（home_page 每次 build 重复订阅） | `home_page.dart:50-59` | 导航往返测试监听器数量不增长 |
| APP-11 | done | 拆分上帝对象 `UserData`/`BaseData` | — | **完成证据**：拆为 `BreedCatalog`/`AppUiState`/`SocialStore`/`LocationService`/`SessionStore`/`PetStore`；UserData 缩为 153 行后更名 `AuthController` |
| APP-12 | done | 架构规则脚本 `tool/arch_check.dart`（禁止 base_widget→network、model→data、main.dart 反向依赖） | — | 接入 app CI  **完成证据**：`tool/arch_check.dart` 棘轮（12 条已知违规），已接入 App CI。 |

## P1 — 仓库/基础设施

| ID | 状态 | 事项 | 证据 | 完成标准 |
|---|---|---|---|---|
| INFRA-01 | todo | OpenAPI 契约 lint（redocly/spectral）+ operationId 唯一性 + 路由 parity | 现有 CI 只 `yaml.safe_load` | CI 在契约漂移时失败 |
| INFRA-02 | done | `StandardResponse` 在 OpenAPI 中建模 | `api/openapi.yaml` | **完成证据**：77 条 200 响应以 `allOf` 引用信封；错误响应共用同一 schema；重复的 `ErrorResponse` 已删除；contract lint 强制 |
| INFRA-03 | done | 生产部署：唯一 compose + 健康检查 + env 引导 | `deploy/docker-compose.yml` | 根重复 compose 已删；healthcheck 已在；**完成证据**：README/env 已按 deploy compose 重写 |
| INFRA-04 | done | Go CI 缓存 + `-race`；测试目录已入库（本轮完成） | `.github/workflows/backend-ci.yml` | CI 绿；缓存命中  **完成证据**：setup-go cache；测试已入库；CI 现在真的执行 105 个集成测试。 |
| INFRA-05 | done | 明确 `api/openapi.yaml` 变更也必须触发 CI（当前 paths 只匹配 `ft-backend-go/**`） | `backend-ci.yml` | 契约变更触发校验  **完成证据**：backend-ci paths 增加 `api/**` 与 contract lint。 |
| INFRA-06 | todo | 仓库产物清理：`followcat/references/` 32MB 二进制（exe/dll/bin）移到外部存储或 LFS | `followcat` | clone 体积显著下降；文档保留说明 |
| INFRA-07 | todo | Web 仓库清理（仅当决定不立即归档）：删除 `.DS_Store`×3、`.idea/`×5、二选一 lockfile | `followcat_web` | `git ls-files` 无 IDE/OS 文件 |

## P2 — 防回归与长期

| ID | 状态 | 事项 | 完成标准 |
|---|---|---|---|
| GOV-01 | done | Go 架构测试：禁止跨领域 import（白名单 secpass）、禁止 repo 引入 httpserver | `go test ./internal/arch`  **完成证据**：`internal/arch/arch_test.go` 四条规则；pkg 不得依赖 internal；repo 不得依赖 HTTP；handler 不得用 pgx。 |
| GOV-02 | todo | Go deadcode 门禁（`golang.org/x/tools/cmd/deadcode`） | CI 无新增死代码 |
| GOV-03 | doing | App analyzer 基线棘轮 | format/analyze/test/arch/ui_rules/api_path 全绿；warnings **112**、infos 1,867（起点 279/2,523） |
| GOV-04 | todo | 文档数量上限：ARCHITECTURE/PROGRESS/TASK_POOL/ADR/history + 产品文档；禁止新增会话日志到根目录 | 根目录仅 README + LICENSE |

## 已完成（本轮及此前）

| ID | 事项 | 证据 |
|---|---|---|
| DONE-01 | 建立隔离 worktree（root + app），基线提交 | `refactor/architecture-governance` 分支 |
| DONE-02 | 根 `.gitignore` 不再吞掉 `test/`/`scripts/`；105 个集成测试入库 | commit `1e530b5` |
| DONE-03 | 移除 17MB 编译产物 `ft-backend-go/api` | `1e530b5` |
| DONE-04 | 删除死代码 ~750 LOC（server.go、ws/handler、noop_stubs、signature、queries、死符号） | `e0f0ca1`、`16a22db`、`e16c2f0` |
| DONE-05 | 统一 7×decodeJSON / 5×parseID / 4×ctxUserID 到 `pkg/httpserver` | `b8722d9` |
| DONE-06 | WS/notify 身份与响应信封统一；测试密钥去泄漏 | `ea2d37c` |
| DONE-07 | CORS 配置真正生效 + 表驱动测试 | `88e9b8d` |
| DONE-08 | App P0 启动缺陷修复（Get facade 递归、6 单例、FLoading、timer） | followcat `6d36d29` |
| DONE-09 | App 密钥明文替换 + 重复配置删除（`.gitignore.staged`、`pubspec.target.yaml`） | followcat `d6a60f2` |
| DONE-10 | 根 docker-compose 删除（唯一 compose 在 `ft-backend-go/deploy/`）；env 示例对齐 | 本轮 |
| DONE-11 | 文档收敛：历史移到 `docs/history/`，硬件文档归位 `docs/hardware/`，建立本文件/ARCHITECTURE/PROGRESS/ADR | 本轮 |
| DONE-12 | App CI 移入 App 仓库（正确触发路径 + 版本匹配）；根仓库删除永不触发的 app-ci | 本轮 |
| DONE-13 | 唯一 router 组装点 + 路由↔OpenAPI 双向 parity 棘轮 | root `2418b7a` |
| DONE-14 | 领域错误统一为 AppError；无效验证码 500→400；删除 3 套 mapErr | root `a5c0012`、`313417a` |
| DONE-15 | WS Hub/Conn 契约唯一，删除 4 个 adapter；FCM adapter 归位 notify | root `d6fd8bd`、`01a8e44` |
| DONE-16 | 可执行 Go 架构规则（跨域/分层/DB/HTTP） | root `01a8e44` |
| DONE-17 | 契约 lint + 契约变更触发 CI + Go cache | root `6c807b6` |
| DONE-18 | App token 契约（snake_case）+ 单一 Authorization 写入 | followcat `ec0e9e6` |
| DONE-19 | 删除 27+6 个零引用 Dart 文件（约 4.4k LOC） | followcat `2574e33`、`a69e573` |
| DONE-20 | 依赖清理：删 17 个未用包、补 3 个隐藏依赖、锁定 blufi | followcat `ffb33c9` |
| DONE-21 | `eventBus` 去 main.dart 环（37 文件）；`tool/arch_check.dart` 棘轮 | followcat `a69e573` |
| DONE-22 | 全量 dart format + CI 强制格式 | followcat `977c17b` |
| DONE-23 | `config` → `userconfig`；环境配置只剩 configapp | root `6006264` |
| DONE-24 | 生产环境不再把邮箱验证码写日志；stub/未配置启动告警 | root `df15bd1` |
| DONE-25 | `tool/ui_rules.dart`：CJK/裸色值棘轮，接入 App CI | followcat `da373f8` |
| DONE-26 | chat/collar/logout/pet/user_pet sheet 归位；删除死 collar sheet | followcat `e070493`、`d8b708c` |
| DONE-27 | network 层与 UI 解耦（注入回调 + media_saver）；修复反转的邮箱校验 | followcat `b904758` |
| DONE-28 | model 变纯数据（体重/性别/isMine）；arch 规则 0 容忍违规 | followcat `915ff66`、`d8b708c` |
| DONE-29 | OpenAPI 信封建模：77 条 200 响应 allOf StandardResponse；删除 ErrorResponse；lint 强制 | root `b336428` |
| DONE-30 | 上传改为 Bearer-only（ADR-0006）；App 上传修复（uuid/信封/共享客户端/null 安全） | root `8dac576`、`ce6c9cf`；followcat `261329a` |
| DONE-31 | App 单一 toast 实现，移除 fluttertoast 与未用 path 依赖 | followcat `7c8edc0` |
| DONE-32 | `/v1/pics/{userid}` 路径修正（原传 pet id，后端会 403） | followcat `261329a` |
| DONE-33 | JSON 1MiB / multipart 12MiB 请求上限；413 入契约；`/uploads/*` 禁目录列举 | root `9a6220e` |
| DONE-34 | social self-target 真正改为 400（修正 round-2 未生效的改动）；新增 social 单测 | root `929a348` |
| DONE-35 | 删除 userconfig 纯转发 service；类型移至 types.go | root `1bcb08d` |
| DONE-36 | 访问日志/错误日志携带 request_id | root `198c4ed` |
| DONE-37 | App API 路径 SSOT：`ApiPaths` + `tool/api_path_check.dart`（禁止其他文件出现 /v1 字面量） | followcat `644c608` |
| DONE-38 | 上传路径拒绝 400、缺失身份 401（原全部 500） | root `7b42163` |
| DONE-39 | user/config not-found 返回 404，契约补 404 | root `9d90d02` |
| DONE-40 | App 请求日志仅 debug + 脱敏（Authorization/FC-Sign/密码/验证码） | followcat `53d932a` |
| DONE-41 | 删除 WiFi/热点 SSID+明文密码日志 | followcat `abe1805` |
| DONE-42 | `print()` 棘轮（per-file 基线）；清理 place_logic 的 29 处调试输出 | followcat `ff7f7a5` |
| DONE-43 | 全量迁移到 `AppLog`（debug-only）；`print()` 基线归零并由 CI 强制 | followcat `e177af2` |
| DONE-44 | 契约中 12 处 Java 时代过时说明重写为当前行为；删除孤立 Pagination schema | root `a6d58ac` |
| DONE-45 | 快照删除接口恢复 + GetPic 所有权校验；集成测试覆盖 | root `530ae90` |
| DONE-46 | 删除 3 个页面内的死网络代码（setting_status/find/chat），page→network 文件 7→3 | followcat `52718fb` |
| DONE-47 | 公共写接口按 IP+路径限流；客户端 IP 解析统一并修复 SMS 代理头无条件信任 | root `716edd9` |
| DONE-48 | 密码登录按账号锁定（10 次/15 分钟），成功后清零 | root `6ccf64f` |
| DONE-49 | 丢失宠物发布逻辑下沉到 logic；修复重复上传同一 XFile 的 bug | followcat `7a52230` |
| DONE-50 | 登录锁定策略配置化（LOGIN_MAX_ATTEMPTS / LOGIN_WINDOW） | root `eb55a2e` |
| DONE-51 | BaseData 拆为 BreedCatalog + AppUiState；删除 31 处旧引用与 15 个未用 import | followcat `187a1fe` |
| DONE-52 | UserData 的 social 段拆为 SocialStore（关注/收藏 id 集与刷新） | followcat `1e04860` |
| DONE-53 | UserData 的 position 段拆为 LocationService（31 处引用迁移，行为保持不变） | followcat `9714365` |
| DONE-54 | UserData 的 session 段拆为 SessionStore（~87 处引用、20 个文件） | followcat `8cb660a` |
| DONE-55 | UserData 的 pet/collar 段拆为 PetStore（~257 处引用） | followcat `90b5093` |
| DONE-56 | UserData 缩为 153 行后更名 AuthController（15 处引用） | followcat `38482e2` |
| DONE-57 | 两个配对页网络调用下沉；page→network 文件 3→0；统一 CollarPairingService/PairingActions | followcat `f370fdf` |
| DONE-58 | 删除 11 个零引用私有 widget/helper；裸色值 359→343、warnings 172→161 | followcat `eab4554` |
| DONE-59 | FUtil 删除 17 个零调用 helper（290→172 行） | followcat `dcd845c` |
| DONE-60 | 删除 DateTimeUtil/FTime 的 6 个零调用 helper | followcat `9a3a278` |
| DONE-61 | OpenAPI 将 11 条无实现的 tag/email/vcode 操作标记 deprecated + 说明 | root `af38f0f` |
| DONE-62 | 6 份重复的 60s 重发倒计时收敛为 `util/countdown.dart`，修复 dispose 崩溃 | followcat `fc0f09a` |
| DONE-63 | 合并 94% 重复的 pairFirst 页面到 PairPage（nextRoute 参数），删除重复页+logic+路由 | followcat `a45ced4` |
| DONE-64 | 4 个底部弹窗的 kumi popup chrome 统一到 `PopupWindow.showSheet` | followcat `6775478` |
| DONE-65 | 白/黑/品牌蓝等重复色值收敛到 FColor token；裸色值 338→123 | followcat `3403ad3` |
| DONE-66 | 删除未使用的局部变量/字段与死平台探测方法；warnings 133→112 | followcat `3b00c98` |
| DONE-67 | 清理 62 个 dead null-aware、死 snapshot/倒计时块；warnings 112→3 | followcat `98c5ab4` |
| DONE-68 | 删除从 main 不可达的 dropdown_search 组件（3 文件） | followcat `fea84fe` |
| DONE-69 | 修复最后一个告警：用 collarList.isEmpty 判断无项圈 | followcat `2ebd809` |
| DONE-70 | CI 将 analyzer warnings 设为 fatal，锁定 0 warning | followcat `7077aed` |
| DONE-71 | 删除 9 个无导航的路由与 15 个不可达页面/文件（-1,596 行） | followcat `ac79587` |
| DONE-72 | 新增 `tool/reachable_check.dart` 并接入 CI，禁止不可达文件 | followcat `d09e1f8` |
| DONE-73 | 批量 const 归一（897 处），infos 1,718→681 | followcat `710c1d3` |
| DONE-74 | 批量风格归一（337 处），infos 681→318 | followcat `df2a953` |
| DONE-75 | 第二批安全风格修正 + State 返回类型公开化，infos 318→232 | followcat `b4cabf3` |
| DONE-76 | 迁移 deprecated Flutter API + 65 处安全修正，infos 232→143 | followcat `414d4f7` |
| DONE-77 | 最后 6 处 deprecated 清零（GoogleMap.style / PopScope），infos 143→137 | followcat `35d251b` |
| DONE-78 | ARCHITECTURE.md 全面校准到当前代码（分层/store/门禁/契约） | root `58e8c21` |
| DONE-79 | 修正 helper/参数命名，infos 137→128 | followcat `9fb670d` |
| DONE-80 | 删除 GetX shim 中无调用的 API（Rx 别名/assignAll/toggle/context/height） | followcat `9773677` |
| DONE-81 | 新增 shim importer 棘轮（基线 123→118）并接入 CI | followcat `6ce23a5` |
| DONE-82 | configapp 启动校验/默认值测试，后端测试包 17→18 | root `5b48da4` |
| DONE-83 | 页面/模型 snake_case 标识符改为 lowerCamelCase（wire key 不变），infos 128→102 | followcat `3d86efb` |
| DONE-84 | 修复 21 处 `Rx<T> == raw` 恒假比较（find 热点 UI/头像选中/地图模式），infos 102→81 | followcat `66f1021` |
| DONE-85 | 修复 6 处 async gap 后使用 BuildContext；删除 login 的空 loading 辅助，infos 81→75 | followcat `c04d274` |
| DONE-86 | 将 `use_build_context_synchronously` 与 `unrelated_type_equality_checks` 提升为 error | followcat `e2630bf` |
| DONE-87 | isEmpty/字符串插值/枚举命名/局部下划线归一，infos 75→49 | followcat `c55a7ae` |
| DONE-88 | 22 个 createState 公开类型、9 个多余 Container、死字段/类型/lint 清零：**0 diagnostics** | followcat `ec2dc01` |
| DONE-89 | CI 改为 `flutter analyze --fatal-infos`，锁定零诊断 | followcat `8185b8d` |
| DONE-90 | message/setting_status/album/find 的 eventBus 订阅纳入 lifecycle 取消 | followcat `ae70f37` |
| DONE-91 | 全部 AppLog 日志改为英文，硬编码 CJK 462→213 | followcat `4f6c154` |
| DONE-92 | 删除未使用的 extended_image 直接依赖及 2 个传递依赖 | followcat `46d89a0` |
| DONE-93 | 集成测试覆盖公共写限流 429 与 `AUTH_RATE_LIMIT_PER_MINUTE=0` 关闭 | root `fb435d2` |
| DONE-94 | 15 个受保护端点的 401 回归测试，防止路由被误挂到公开组 | root `3d352cf` |
| DONE-95 | Auth/Sign 中间件 9 个单测（缺失/伪造/篡改/body 还原/GET 放行/密钥缺失） | root `6d6e782` |
| DONE-96 | 删除 IDE 模板 TODO 与 4 个空 lifecycle override | followcat `052075b` |
| DONE-97 | 删除 3 个无导航路由/页面；新增 `route_check.dart` 防重复路径/孤立路由/表不一致 | followcat `82d9e07` |
| DONE-98 | 删除 3 个未用 FColor token 与 Nav 的 4 个空过渡 API | followcat `f21a11d` |
| DONE-99 | 删除 3 个无调用方的 `ApiPaths` builder | followcat `7bf26cf` |
| DONE-100 | `api_path_check` 增加“每个 ApiPaths 成员必须有调用方”门禁 | followcat `f233ff1` |
| DONE-101 | 删除 78 个无引用的翻译 key（language.dart 445→279 行） | followcat `b353417` |
| DONE-102 | 移除对动态值调用 `.tr`（collar cid/version） | followcat `cbc73c7` |
| DONE-103 | 新增 DecodeJSON / SignMiddleware fuzz 目标（种子随 go test 执行） | root `e3b04b6` |
| DONE-104 | 静态文件服务禁止目录穿越（`../`、`%2e%2e`）回归测试 | root `1b05334` |
| DONE-105 | 删除 tag/email 契约与 46 个孤立 schema；spec-only allowlist 清零 | root `8f1d606` |
| DONE-106 | API-03：vcode/check_phone/宠物删除验证码/丢失开关落地；删除无后端 GPS 上传 | root + followcat |
| DONE-107 | 翻译补齐 + CJK 清零 + `i18n_check` CI 门禁 | followcat `c536ed6` |
| DONE-108 | 三个注销流程共享 `CodeConfirmForm`（APP-02） | followcat `17b62f0` |
| DONE-109 | 删除 4 个空 GetX controller 与 GetBuilder 包装 | followcat `900891e` |
| DONE-110 | 新增 `AppState`，迁移 17 处 `Get.appUpdate` | followcat `7fcc238` |
| DONE-111 | `GetMaterialApp` 内部切换为 `go_router`/`MaterialApp.router` + 路由表测试 | followcat `d38a871` |
| DONE-112 | LoginPage 自持 controller + `context.push` 导航 | followcat `bf3ac96` |
| DONE-113 | HomeLogic 改 `ChangeNotifier`，home 去 shim | followcat `5655297` |
| DONE-114 | device 详情页删除未使用 controller | followcat `b3916ee` |
| DONE-115 | TipDialog 删除空 controller | followcat `7916fa5` |
| DONE-116 | CatInfoPage 自持 controller（pet 切片） | followcat `457700b` |
| DONE-117 | SettingStatusDefaultPage 自持 controller，去 shim | followcat `a923fb4` |
| DONE-118 | chat 参数控制器删除（argument holder） | followcat `b5a0341` |
| DONE-119 | MessagePage 自持 controller，去 shim | followcat `229dc9e` |
| DONE-120 | ChangeWifiPage 自持 controller | followcat `f5154a2` |
| DONE-121 | 归档 followcat_web 只读快照（WEB-01） | root `0961c96` |
| DONE-122 | subtree 合并 followcat 为 monorepo（REPO-01） | root `9c0ee8f`/`424e0c3` |
| DONE-123 | ResetPasswordPage 自持 controller | followcat `bc5bad3` |
| DONE-124 | RegisterPage/RegisterCodePage/AccountPage 自持 controller | followcat `34461c4` |
| DONE-125 | SettingLogic 删除；GeneralPage 自持 controller | followcat `48580a6` |
| DONE-126 | AboutLogic 删除；login 三个子页面自持 controller | followcat `d283e2d`/`10fff80` |
| DONE-127 | 三个删除流程页面自持 controller | followcat `5b90852` |
| DONE-128 | ForgotPassword/OtherAllCatInfo 自持 controller | followcat `5acae90` |
| DONE-129 | CatRegisterPage 自持 controller + go_router 导航 | followcat `d45e5e6` |
| DONE-130 | AlbumPage 自持 controller + go_router 导航 | followcat `363ee48` |
| DONE-131 | AlbumPhotoTakingPage 自持两个 controller | followcat `6c9f901` |
| DONE-132 | CatLostPublish/EndDrawer 自持 controller | followcat `97625b9` |
| DONE-133 | Pair/ PairWifi/ PairWifiFirst 迁移 | followcat `fe793c4` |
| DONE-134 | CatFriendsPage 去重复 controller | followcat `45c31e5` |
| DONE-135 | CatDetail/OtherCatDetail/BindEmail 自持 controller | followcat `d83aec8` |
| DONE-136 | MyDetail/MyDetailPreview 去重复 controller | followcat `531155c` |
| DONE-137 | FindPage 自持 controller | followcat `b89a54b` |
| DONE-138 | PlacePage 自持 controller；App 内 `Get.put` 清零 | followcat `90de9c4` |
| DONE-139 | 全部 GetBuilder/Get.delete 清零 | followcat `295f473` |
| DONE-140 | 新增 AppController；welcome/end-drawer/cat-register 去 shim | followcat `968daff` |
| DONE-141 | Reset/Forgot password 去 Rx/shim | followcat `a5bc49e` |
| DONE-142 | SetPassword/Account 去 Rx/shim | followcat `1e663e8` |
| DONE-143 | General/GeneralLogic 去 Rx/shim | followcat `8f87ea4` |
| DONE-144 | CatLostDetail 去 Rx/shim | followcat `b4ccd19` |
| DONE-145 | CatFriendsLogic 去 Rx/shim | followcat `17c62ab` |
| DONE-146 | PetProfilePicker / CatFriendsDetail 去 Rx/shim | followcat `11db5e0`/`cca95bd` |
| DONE-147 | DelectedPet 去 Rx/shim | followcat `f5bdd27` |
| DONE-148 | DelectedAccount/DetachCollar 去 Rx/shim | followcat `3579b39` |
| DONE-149 | AlbumLogic 去 Rx/shim | followcat `2a3aad9` |
| DONE-150 | AccountEdit 去 Rx/shim | followcat `3a64545` |
| DONE-151 | LoginLogic 去 Rx/shim | followcat `dde6c27` |
| DONE-152 | CatInfoLogic 去 Rx/shim | followcat `07a2cc5` |
| DONE-153 | CatDetailLogic 去 Rx/shim | followcat `ac599b0` |
| DONE-154 | RegisterLogic 去 Rx/shim | followcat `cc99216` |
| DONE-155 | ChangeWifiLogic 去 Rx/shim | followcat `8e5d4f6` |
| DONE-156 | OtherCatDetail 去 Rx/shim | followcat `fd564d1` |
| DONE-157 | CreateAccount 去 Rx/shim | followcat `5fbe8ae` |
| DONE-158 | PairWifiFirst 去 Rx/shim | followcat `9d74eab` |
| DONE-159 | Rescue 去 Rx/shim | followcat `58972cf` |
| DONE-160 | MyDetailsPreview 去 Rx/shim | followcat `978c033` |
| DONE-161 | MyDetailsEdit 去 Rx/shim | followcat `c23ae47` |
| DONE-162 | CatLostPublish 去 Rx/shim | followcat `4c8ff2a` |
| DONE-163 | FindLogic 去 Rx/shim | followcat `5723840` |
| DONE-164 | PlacePage 去最后一个 Obx（合并 Listenable） | followcat `fed500f` |
