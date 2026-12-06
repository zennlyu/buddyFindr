# 治理收敛报告（2026-12-06）

本报告记录 FurTrax 架构治理在**未依赖产品/运维决策**的范围内已经收敛的状态，
以及继续推进所缺的输入。后续轮次应以此为准，而不是重新审计。

## 1. 当前权威状态

| 维度 | 状态 |
|---|---|
| 仓库拓扑 | 三个独立 Git 仓库：根（Go/OpenAPI/docs）、`followcat/`（Flutter）、`followcat_web/`（Vue 旧站） |
| 治理分支 | `refactor/architecture-governance`（根与 followcat 各一个隔离 worktree） |
| 后端 | Go 1.22，18 个测试包全绿；`gofmt`/`go vet` 零问题 |
| 契约 | OpenAPI 72 paths / 83 ops / 119 schemas；路由↔契约双向 parity；`contract_lint.py` 通过 |
| App | 199 个 Dart 文件；**0 errors / 0 warnings / 0 infos**；format/arch/reachable/route/shim/ui/api_path 全部 CI 强制 |
| 设计 ratchet | 硬编码 CJK 213、裸色值 107、`print()` 0；基线只允许下降 |
| GetX shim | 118 个 importer（基线只减不增） |
| 路由 | 46 条，全部有调用方且与 GetPage 一一对应 |

## 2. 已建立的防回归门禁

根仓库 CI：

- `gofmt -l`、`go vet ./...`、`go test ./...`（含契约 parity、上传鉴权、限流、受保护路由 401）；
- `scripts/contract_lint.py`（OpenAPI 3、唯一 operationId、引用完整、200 信封）。

`followcat` CI：

- `dart format --set-exit-if-changed`
- `flutter analyze --fatal-infos`（零诊断政策）
- `tool/arch_check.dart`（分层边界）
- `tool/reachable_check.dart`（所有 lib 文件从 main 可达）
- `tool/route_check.dart`（无重复/死路由、路由表一致）
- `tool/shim_ratchet.dart`（GetX 使用量只减不增）
- `tool/ui_rules.dart`（CJK/裸色值/print 基线只减不增）
- `tool/api_path_check.dart`（`/v1` 路径唯一来源 + 每个 ApiPaths 成员有调用方）

## 3. 已完成的治理（摘要）

- 删除两个上帝对象（`BaseData`、`UserData`），拆为
  `BreedCatalog` / `AppUiState` / `SessionStore` / `PetStore` /
  `SocialStore` / `LocationService` / `AuthController`。
- 页面级网络调用清零；网络/业务逻辑收敛到 logic + service。
- 重复的倒计时、弹窗 chrome、配对网络调用各保留唯一实现。
- 死代码清扫：不可达页面/路由、未用 FUtil/日期 helper、未用依赖与 token、
  780+ 行 analyzer 修复、0 诊断。
- 测试补齐：登录锁定、公共写限流、受保护路由 401、Auth/Sign 中间件、
  JSON/签名 fuzz、静态文件穿越、config 启动校验。

## 3.1 决策已批准（2026-12-06）

项目所有者已批准本报告第 4 节的全部建议，相关任务状态已从 `blocked` 改为
`doing`，执行顺序见 `TASK_POOL.md`。本报告保留为当时快照。

## 4. 决策记录（已批准，执行中）

| 任务 | 需要谁决定 | 阻塞原因 |
|---|---|---|
| `APP-01` | 架构负责人 | 迁移到 `AppState` + `go_router` 是重大架构变更；ADR-0004 仍为 proposed，且 shim 仍有 118 个 importer |
| `APP-02` | 产品 | 三个注销弹窗是否合并为同一交互、保留哪些文案/流程 |
| `APP-I18N-01` | 产品/本地化 | 53 个 `.tr` key 缺中文翻译；剩余 213 处硬编码 CJK 是否全部抽取 |
| `APP-LOC-01` | 产品 | 登录是否必须开启定位；当前 `ensurePermission` 疑似反转 |
| `SEC-01` | 运维 | 轮换 FC-Sign 密钥并清除 3 个仓库历史中的旧密钥 |
| `REPO-01` | 架构负责人 | 三仓库是否收敛为 monorepo（subtree 推荐） |
| `API-01` | 产品 | tag/email 家族实现还是从契约删除（当前标 deprecated） |
| `API-03` | 产品/后端 | 剩余 App-only 路径（`check_phone`、`vcode/*`、`pet/{id}/gps`、`lost/{id}/is_lost`）的去留 |
| `WEB-01` | 产品 | `followcat_web` 归档或删除 |
| `SEC-04` | 产品/基础设施 | 上传文件 public-by-URL 是否改为签名 URL |

## 5. 恢复方式

1. 由决策人更新 `docs/TASK_POOL.md` 中对应任务状态并给出结论；
2. 重新运行两个 worktree 的验证命令（见 `README.md` / CI）；
3. 按 `docs/adr/` 与任务池继续下一轮，无需重新做全量审计。
