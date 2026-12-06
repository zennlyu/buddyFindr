# Archived: followcat_web

- 来源仓库：独立 `followcat_web` 仓库
- 归档提交：`556e4ea`（`git archive HEAD`，不包含未提交改动与 `.git`）
- 状态：**只读历史参考，不构建、不部署**
- 原因：9/18 后端端点已不存在；FC-Sign 写死；Vue 2 技术栈停止维护
- 安全：归档副本中的 FC-Sign 密钥/散列已替换为 `REDACTED`；Mapbox/AMap 等凭据需按 `SEC-02` 轮换
- 决策：[ADR-0005](../adr/0005-legacy-web-app.md)

吊牌落地页由后端 `GET /v1/sn/{tag_id}` 302 到 `https://followcat.me/tag/info.html` 承担。
