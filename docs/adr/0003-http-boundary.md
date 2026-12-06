# ADR-0003 · HTTP 边界的唯一标准实现

- 状态：**accepted**（部分已实现）
- 日期：2026-12-06

## 背景

后端每个领域包各自实现了 7 份 JSON 解码、5 份 ID 解析、4 种错误映射、2 套身份读取；
`pkg/httpserver` 里还并存过一套从未调用的 router/server 组装。结果是同一个语义有多个
实现，修一处漏六处。

## 决策

`pkg/httpserver` 是 HTTP 边界的唯一权威实现，拥有：

- 信封：`StandardResponse` + `RespondOK/RespondError`
- 身份：`UserIDFromRequest` / `UserIDFromContext`
- 路径参数：`PathID`
- 请求解码：`DecodeJSON`（解码 + validator，统一 `VALIDATION_FAILED`）
- 中间件：`Sign` / `Auth` / `CORS` / `Logger` / `Recover` / `RequestID`

领域包只能：定义自己的 DTO 与业务错误，调用上述函数；**不得**再实现同名能力。
唯一 router 组装点是 `cmd/api/main.go`（后续将提取 `BuildRouter` 供测试共用）。

## 后果

- 已删除 6 个纯重复 `dto.go`、`user/errors.go`、`server.go`、`pkg/ws/handler.go`、
  `internal/signature`。
- 待完成：领域错误 → `AppError` 的统一映射（`BE-01`）；`BuildRouter` 抽取（`BE-03`）。
