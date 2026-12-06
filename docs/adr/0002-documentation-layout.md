# ADR-0002 · 文档单一入口与历史归档

- 状态：**accepted**
- 日期：2026-12-06

## 决策

根目录只保留 `README.md`（唯一入口）与 `LICENSE`。其余文档按角色固定位置：

| 位置 | 角色 | 维护者 |
|---|---|---|
| `README.md` | 是什么 / 怎么跑 | 所有人 |
| `api/openapi.yaml` | 唯一 HTTP 契约 | API 负责人（机器校验） |
| `docs/ARCHITECTURE.md` | 当前真实架构、边界、修改指南 | tech lead |
| `docs/TASK_POOL.md` | 唯一任务/决策清单 | tech lead |
| `docs/PROGRESS.md` | 只追加的进度与验证证据 | tech lead |
| `docs/adr/` | 决策记录 | 决策者 |
| `docs/hardware/` | 硬件方案与决策日志 | 硬件负责人 |
| `docs/history/` | 过期文档/会话日志（只读） | 不维护 |
| `ft-backend-go/README.md` | 后端运行细节 | 后端 |

禁止：把“当前状态”写成多份互相矛盾的文档；把会话日志放到根目录；
以日期数字（schema/测试数量）作为唯一事实来源（必须由脚本生成或删除）。

## 后果

- `PROJECT_REVIEW`/`REFACTOR_SUMMARY`/`EXECUTION_STATE` 移入 `docs/history/` 并加
  HISTORICAL 横幅；新的任务状态只写 `TASK_POOL.md`。
- `DESIGN_HARDWARE.md` 移入 `docs/hardware/`，与 decision-log 同目录，链接已修正。
