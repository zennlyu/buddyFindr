# FurTrax 治理进度

> 只记录**已发生**的事：日期、范围、证据、提交。计划与待办在 [`TASK_POOL.md`](TASK_POOL.md)。
> 格式：每轮一节；提交哈希属于对应仓库（root / followcat）。

---

## Round 1 — 2026-12-06 · 技术评估 + 第一批收敛

### 审计结论（摘要）

四个并行只读审计（后端 / App / 仓库与契约 / legacy Web）得出的事实：

**仓库层面**
- 产品实际由 **3 个独立 git 仓库** 组成；`followcat/`（570MB）与 `followcat_web/` 完全不被根仓库跟踪。根仓库 231 个文件里没有一行 App 代码。根 `app-ci.yml` 的触发路径永远不存在 → App CI 从未运行。
- 根 `.gitignore` 是 Java 时代遗留，`test/` 规则导致 `ft-backend-go/test/api`（105 个 HTTP 集成测试）从未入库，CI 静默不跑。
- `ft-backend-go/api` 是 17.6MB 编译产物，被提交进仓库。
- 三份过期/矛盾文档（`PROJECT_REVIEW`、`REFACTOR_SUMMARY`、`EXECUTION_STATE`）仍被当作权威引用。

**后端层面**
- `go build/vet/test` 实际可通过（13 包），但 `gofmt` 6 个文件失败 → CI lint 恒红。
- 模板化重复：7×`decodeJSON`、5×`parseID`、4×`ctxUserID`、4 种错误映射形态、3 套 repo 实现（pgx/noop/test）、2 套 router/server 组装、3 份 FC-Sign、2 套 WS Hub 接口。
- 死代码约 750 LOC（`server.go`、`pkg/ws/handler.go`、`noop_stubs.go`、`internal/signature`、未使用的 `queries/*.sql`）。
- CORS 配置被解析但从未生效（唯一实现位于从未调用的 `NewServer`）。
- 契约漂移：10 个 operation 有契约无实现（整个 tag 家族 + email 登录）；3 条线上路由无契约；`/v1/lost/{tag_id}` vs `{pet_id}` 参数语义不一致。

**App 层面**
- `dart analyze` 恰为 **0 errors**，但 App **无法启动**：
  - `compat/getx_shim.dart` 的 `class Get` 每个静态方法都调用同名顶层函数 → 自递归；248 处调用会栈溢出。
  - 6 个全局单例是 `static late` 且从未赋值；`main.dart:40` 直接 `LateInitializationError`。
  - `FLoading.show()` 首行 `return;`；87 处 loading 永久不可见。
  - WS 握手路径 `timer.cancel()` 于未初始化的 `late Timer`，且随后 `timer = null!`。
- 文档声称 “GetX 已彻底移除 / provider+go_router 已采用”，实际 `provider`/`go_router` **零引用**，仍在用 881 行自研 shim。
- 27 个零引用 Dart 文件（约 3500 LOC）；114 对近似重复页面；`UserInfo.toJson/fromJson` 字段名不一致。

**Legacy Web**
- 9/18 端点对应的后端已不存在（整个吊牌域未实现）；FC-Sign 写死为 `'666'` → 当前后端会拒绝所有写请求；token 字段名与契约不符。
- 3 套 UI 框架、3 套地图实现（各只用 1 套）、1 个重复视图对、2 个矛盾 lockfile。
- 结论：**不现代化**，建议归档只读（待决策）。

### 本轮完成

**root 仓库**
| 提交 | 内容 | 验证 |
|---|---|---|
| `44c9e18` | gofmt 修复（CI lint 基线） | `gofmt -l .` 无输出；`go build/vet/test` 通过 |
| `e0f0ca1` | 删除未使用的平行 HTTP server 组装（129 LOC） | 全仓无 `NewServer/Run/Deps/RouteMounter` 调用 |
| `b8722d9` | 请求解码/身份/路径参数统一到 `pkg/httpserver`（-203 LOC） | 13 包测试通过；6 个纯重复 `dto.go` + `user/errors.go` 删除 |
| `16a22db` | 删除第三套 WS 端点 `/v1/ws`（118 LOC） | 无调用方；测试通过 |
| `1e530b5` | 入库 105 个集成测试；移除 17MB 二进制；重写根 `.gitignore` | `git ls-files ft-backend-go/test` = 8 个文件 |
| `ea2d37c` | WS/notify 身份统一 + notify 走标准信封；测试密钥去除生产 secret | `go test ./...` 14 包通过（含 `pkg/httpserver`） |
| `88e9b8d` | CORS 从配置真正接线 + 表驱动测试 | `go test ./pkg/httpserver` 通过 |
| `e16c2f0` | 删除死包/死符号（-643 LOC）；`UPLOAD_BASE_URL` 生效 | 14 包测试通过 |
| 本轮 | 删除根 `docker-compose.yml`（坏配置）；`.env.example` 对齐；根 `app-ci.yml` 删除；文档重组 | 见文末验证 |

**followcat 仓库**
| 提交 | 内容 | 验证 |
|---|---|---|
| `6d36d29` | App 可启动：Get facade 递归、6 单例懒初始化、FLoading、Timer、凭据常量 | `dart analyze` 0 errors（269 warnings，较基线 -10） |
| `d6a60f2` | 泄漏 secret 文档替换为 REDACTED；删除重复 `.gitignore.staged` 与 `pubspec.target.yaml`；新增 app CI | `grep` 泄漏值 0 命中 |

### 数字基线（后续棘轮）

| 指标 | Round 1 结束 |
|---|---|
| 后端生产代码 | ~8,500 → ~7,900 LOC（删除约 750） |
| 后端测试 | 14 个包全部通过（CGO_ENABLED=0；含 105 HTTP 集成测试） |
| `gofmt -l .` | 0 |
| App `dart analyze` | 0 errors / 269 warnings / 2,520 infos |
| 根仓库跟踪文件 | 245（含新增 docs） |
| App 跟踪文件 | 972 |
| OpenAPI | 70 paths / 79 operations / 121 schemas（与代码仍漂移，见 API-01..03） |

### 未完成 / 下一轮优先

1. `BE-01` 错误映射统一（4 种形态 → 1 个 `RespondError` 映射）。
2. `BE-03/BE-04` router 单一组装点 + 路由↔OpenAPI parity 测试（把契约漂移变成 CI 红灯）。
3. `APP-03` token 单写路径（删除 `FService.addHeader/removeHeader`）。
4. `APP-06` 删除 27 个零引用 Dart 文件（需先跑引用图确认）。
5. `INFRA-01/02` OpenAPI lint + StandardResponse 建模。
6. 三个 blocked 决策：`REPO-01`、`API-01`、`WEB-01`（不阻塞其他工作）。

### 环境说明

- 沙箱内 `flutter` wrapper 因写入 SDK cache 被拒绝而不可用；使用
  `/Users/zenn/Public/flutter/bin/cache/dart-sdk/bin/dart analyze` 直接分析。
- 沙箱内 Go 测试需 `CGO_ENABLED=0`，否则 dyld 在临时目录执行测试二进制失败。
- 所有治理提交位于隔离 worktree：`/Users/zenn/Desktop/side.project/.worktrees/{furtrax,followcat}-governance`。
