# Architecture Decision Records

状态：`proposed` → `accepted` / `rejected` / `superseded`。
每条 ADR 记录“决策 + 背景 + 备选 + 后果”，不记录实施细节（那在 `PROGRESS.md`）。

| ADR | 标题 | 状态 |
|---|---|---|
| [0001](0001-repository-topology.md) | 仓库拓扑：App/Web 与 umbrella 的关系 | proposed（需用户决策） |
| [0002](0002-documentation-layout.md) | 文档单一入口与历史归档 | accepted |
| [0003](0003-http-boundary.md) | HTTP 边界的唯一标准实现 | accepted |
| [0004](0004-app-state-and-routing.md) | App 状态管理与路由终局 | proposed |
| [0005](0005-legacy-web-app.md) | legacy Vue Web 应用处置 | proposed |
| [0006](0006-upload-auth.md) | 上传仅用 Bearer（不做 body 签名） | accepted |
