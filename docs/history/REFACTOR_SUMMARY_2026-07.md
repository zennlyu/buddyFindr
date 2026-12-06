# FurTrax 项目重构总结

> **HISTORICAL — point-in-time summary (2026-07-25).** Some claims (gofmt, schema counts, test counts) are no longer true. Current state: [`../ARCHITECTURE.md`](../ARCHITECTURE.md).

> 日期：2026-07-25
> 范围：后端 Java → Go 重写 + Flutter App 升级

---

## 一、后端重构（Java → Go）

### 完成状态：L0-L7 全部完成 ✅

| 层级 | 内容 | 端点数 | 测试包 |
|---|---|---|---|
| L0 | 基础设施（Dockerfile/compose/CI/migrations） | — | — |
| L1 | 无状态读（zones/breeds/avatars/sn） | 4 | — |
| L2 | 认证（注册/登录/验证码/第三方/refresh） | 22 | 7 |
| L3 | 用户配置/上传/wifi/hotspot | 8 | — |
| L4 | 宠物/走失（PostGIS 地理查询） | 15 | 3 |
| L5 | 设备/项圈管理 + GPS + 轨迹 | 16 | — |
| L6 | 社交（follow/block） | 7 | — |
| L7 | WebSocket 聊天/通知（多设备/离线/横扩） | 2 WS | 2 |
| **总计** | | **~74 端点** | **12 测试包** |

### 验收
```
go build ./...    → 通过
go vet ./...      → 通过
gofmt -l .        → 无输出
go test -race ./... → 12/12 包通过
```

### PROJECT_REVIEW.md 20 项问题修复对照

| # | 问题 | 修复 |
|---|---|---|
| 1 | `extractUserIdFromToken` 硬编码 1L | `AuthMiddleware` + `UserIDFromContext(ctx)` |
| 2 | password NOT NULL vs 无密码注册 | `users.password` nullable |
| 3 | 第三方登录每次建新号 | 调 FB/Google API 取 `sub`，复合唯一索引 |
| 4 | 密钥硬编码 | 环境变量 + 启动校验 |
| 5 | WS CORS 全开 + token 走 URL | 收紧 origins + token 走 header |
| 6 | 验证码无限流 | Redis 三重限流（60s/日10/IP日100） |
| 7 | 用户信息无权限校验 | 非 self 脱敏 |
| 8 | 缺输入校验 | `go-playground/validator` 标签 |
| 9 | phone 塞 email | `phone` 唯一索引 |
| 10 | 路径拼接 bug | `path.Join` + 防遍历 |
| 11 | prod profile 自激活 | Go 用 env，无 profile |
| 12 | Dockerfile 缺 mvnw | 多阶段 Go 构建 |
| 13 | compose 挂 init.sql | 无坏挂载 |
| 14 | nearby 不过滤状态 | `WHERE status='LOST'` |
| 15 | target/ 入库 | `.gitignore` |
| 16 | V0/V1 死代码 | 每域单一 handler |
| 17 | 响应不一致 | `StandardResponse` |
| 18 | 零测试 | 12 个测试包 |
| 19 | 异常泄露内部 | `AppError` 类型 |
| 20 | WS 单 session | `Map[userID]Set[conn]` + 离线消息 |

### 交付物
- `ft-backend-go/` — 完整 Go 后端（cmd/internal/pkg/migrations/deploy）
- `api/openapi.yaml` — OpenAPI 3.0.3 契约（70 paths, 121 schemas）
- `.github/workflows/backend-ci.yml` — CI（lint/test/build/openapi-validate）

---

## 二、Flutter App 升级

### 完成状态：SDK 升级 + null safety 迁移进行中 🔄

| 阶段 | 内容 | 状态 |
|---|---|---|
| P0 | 清理准备文档 | ✅ |
| P0 | 客户端密钥清理 | ✅ `AppSecrets` 构建期注入 |
| P0 | 仓库产物清理 | ✅ `git rm --cached` |
| P1 | SDK 升级 Dart 2→3 | ✅ Flutter 3.44.8 / Dart 3.12.2 |
| P1 | 不兼容包替换 | ✅ `flutter pub get` 成功 |
| P1 | null safety 编译修复 | 🔄 1126 errors 修复中 |
| P2 | 依赖现代化 | ⏳ |
| P3 | 本地包清理 | ⏳ 部分已处理（flutter_getuuid → device_info_plus） |
| P4 | GetX 移除 → provider + go_router | ⏳ |
| P5 | 网络层重构 | ⏳ |
| P6 | 设备/WS 集成 | ⏳ |
| P7 | 资产清理 | ⏳ |
| P8 | 测试/CI | ⏳ |

### 已替换的不兼容包
| 旧包 | 新包 | 原因 |
|---|---|---|
| `flutter_ip ^0.2.0` | 移除（未使用） | 不支持 null safety |
| `m_loading ^0.0.2` | 移除（未使用） | 不支持 null safety |
| `flutter_facebook_login ^3.0.0` | stub（P2 用 `flutter_facebook_auth`） | 废弃 |
| `flutter_getuuid` (path) | `device_info_plus ^9.1.2` | 不支持 null safety |
| `flutter_swiper 1.1.6` | 子智能体替换中 | 不支持 null safety |

### 关键决策
- **GetX 移除**：作者已弃坑，改用 `provider` + `go_router`（Flutter 团队官方维护）
- **GetX 移除时机**：P4 阶段，先让 null safety 通过再移除

---

## 三、待处理项

| 项 | 类型 | 负责人 | 说明 |
|---|---|---|---|
| 密钥轮换 | 不可逆 | 用户 | 需在外部服务重新生成 |
| git 历史清理 | 不可逆 | 用户确认 | `git filter-repo` 清除泄露密钥 |
| Flutter null safety 修复 | 进行中 | 子智能体 | 1126 errors → 目标 <100 |
| App 依赖现代化 | 待定 | 子智能体 | ~30 个包升级 |
| GetX 移除 | 待定 | 子智能体 | 150+ 页面迁移 |
| 后端 Java 下线 | 待定 | 用户确认 | 全量切流后下线 |
