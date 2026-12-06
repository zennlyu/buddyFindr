# ADR-0005 · legacy Vue Web 应用处置

- 状态：**accepted / implemented**（2026-12-06 归档到 `archived/followcat_web`）
- 日期：2026-12-06

## 背景

`followcat_web` 是 2023 年停止开发的 Vue 2 吊牌网页：9/18 个后端端点在当前 Go 后端
不存在（整个 tag 域未实现）；FC-Sign 写死为 `'666'`，当前后端会拒绝所有写请求；
token 字段名（`accessToken` vs `access_token`）与契约不符；3 套 UI 框架、3 套地图实现；
两个互相矛盾的 lockfile；0 测试、0 CI。

吊牌落地页已由 `GET /v1/sn/{tag_id}` 302 到 `https://followcat.me/tag/info.html` 承担。

## 决策（建议）

**归档只读，不现代化。** 迁移到 `archived/followcat_web`（与 Java 后端同级），
保留为历史行为参考；删除 IDE/OS 垃圾文件；保留一个 lockfile；在 README 标注“不构建”。

若未来仍需要“扫码找宠”页面：新建一个公开、免登录的小服务（基于 `/v1/sn/{tag_id}` +
`/v1/lost/{pet_id}`），而不是复活本仓库。

## 实施记录

- 已用 `git archive 556e4ea` 生成只读快照到根仓库 `archived/followcat_web/`；
- 保留单个 lockfile，密钥替换为 `REDACTED`；
- 新增强制说明 `ARCHIVED.md`，不参与构建/CI；
- 源独立仓库可由所有者删除。

## 后果

- 停止维护第三套前端；减少凭据暴露面（Mapbox/AMap/Fingerprint/WeChat 一并失效）。
- 迁移是不可逆的目录移动，但保留完整 git 历史，可回退。
