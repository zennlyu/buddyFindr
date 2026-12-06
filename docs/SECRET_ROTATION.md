# SEC-01 · FC-Sign 密钥轮换与历史清理 Runbook

> 决策：立即轮换。代码侧只能保证“新旧密钥短暂并存”，真正的密钥生成、部署与
> Git 历史重写必须由仓库管理员/运维在受控环境中执行。

## 1. 影响面

FC-Sign = `hex(hmac_md5(SIGN_SECRET, rawBody))`，用于所有公共/已认证写请求。
旧密钥曾出现在：

- `followcat/references/API.md`、`webAPI.md`
- `followcat_web/src/config/axios.js`
- `docs/history/PROJECT_REVIEW_2026-07.md`

因此必须同时轮换 **服务端 `SIGN_SECRET`** 与 **App 内 `SIGN_SECRET`**。

## 2. 推荐步骤（零停机）

1. **生成新密钥**：`openssl rand -hex 32`，写入 secret manager，不进入仓库。
2. **服务端双密钥窗口**：
   - 新部署设置 `SIGN_SECRET=<new>`、`SIGN_SECRET_PREVIOUS=<old>`；
   - `SignMiddleware` 在窗口内接受任一密钥；
   - 观察日志/指标，确认新客户端已切换。
3. **发布 App**：将 `lib/core/config/app_secrets.dart` 的 `SIGN_SECRET` 换成新值，
   Android/iOS 走正常发版；旧版本在窗口期内仍可用。
4. **关闭窗口**：旧客户端占比可接受后，移除 `SIGN_SECRET_PREVIOUS`。
5. **清理历史**（不可逆，先备份裸仓库）：
   ```bash
   git filter-repo --replace-text replacements.txt --force
   # replacements.txt 每行：old-secret==>REDACTED
   git push --force --all && git push --force --tags
   ```
   三个仓库分别执行；通知所有协作者重新 clone。

## 3. 验收

- 后端只配置新密钥时，旧签名请求返回 401 `SIGN_INVALID`；
- 新 App 签名请求 2xx；
- 三个仓库 `git grep <old-secret>` 无结果（含历史）；
- 旧 web 应用已按 ADR-0005 归档，不再持有任何密钥。

## 4. 当前代码状态

- 工作树中的明文已替换为 `REDACTED`；
- `SignMiddlewareWithPrevious` 已实现双密钥窗口，由 `SIGN_SECRET_PREVIOUS` 启用/关闭；
- 本 runbook 不包含任何真实密钥。
