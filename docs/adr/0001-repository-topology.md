# ADR-0001 · 仓库拓扑：App/Web 与 umbrella 的关系

- 状态：**accepted**（2026-12-06 批准方案 2，执行中）
- 日期：2026-12-06
- 决策者：项目所有者

## 背景

`FurTrax/` 根仓库只有 231 个被跟踪文件（Go 后端、OpenAPI、归档 Java、CI）。
Flutter App（`followcat/`，570MB，1588 个跟踪文件）与 legacy Web（`followcat_web/`）
各自是独立 git 仓库，嵌套在根工作树中但**未被跟踪**，也没有 submodule 声明。

后果：fresh clone 没有 App；根 CI 无法构建 App；三个仓库的 commit 语义不同；
并行 Agent 必须知道自己在哪个仓库；误 `git add followcat` 会生成 gitlink。

## 备选

1. **保持多仓库 + 子模块（submodule）**
   - 优点：历史完全不动；边界清晰；App 可独立发布。
   - 缺点：Agent 需要在子模块内提交；跨仓库改动需要协调两个 PR；契约变更仍需人工同步。
2. **合并为真正 monorepo（`git subtree` 保留历史）**
   - 优点：真正单一 clone/单一 CI/单一 commit 跨端改动；SSOT。
   - 缺点：需要一次迁移提交（把 App 历史并入根仓库）；App 独立发布需改为 tag/产物；
     仓库体积增大（需先清 32MB `references/` 二进制）。
3. **保持现状（三个独立仓库，不声明关系）**
   - 不推荐：已经被证明导致 App CI 死掉、fresh clone 缺半套代码。

## 推荐

方案 2（subtree 合并），分两步：
1. 先清理 App 内 32MB 厂商二进制与 build 产物，统一 `.gitignore`；
2. 用 `git subtree add --prefix=followcat <followcat-remote> main` 合并，保留历史；
   Web 应用按 ADR-0005 归档到 `archived/followcat_web`。

在决策前，根仓库用 `.gitignore` 显式忽略两个目录，防止误提交 gitlink。

## 后果

- 方案 2 后：`README`、CI、契约、App 处于同一 clone；并行 Agent 可在同一 worktree 内工作。
- 迁移期间：所有 App 提交仍发生在 `followcat/` 仓库；根仓库不感知。
