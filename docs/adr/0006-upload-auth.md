# ADR-0006 · Multipart uploads are Bearer-only (no FC-Sign)

- 状态：**accepted**
- 日期：2026-12-06

## 背景

FC-Sign 的算法是 `hex(hmac_md5(secret, rawBody))`。multipart 请求体由客户端
编码器生成（boundary、分段顺序、文件名编码都可能不同），Dio/浏览器无法稳定地
在签名与发送之间复现完全相同的字节。结果：`/v1/upload/*` 永远无法通过
`SignMiddleware`，App 的上传一直是 404/401，且客户端还少了 `{uuid}` 路径段。

## 决策

- 上传路由挂载在独立的 **Bearer-only** 认证组（`internal/app.Deps.AuthenticatedUnsigned`）。
- OpenAPI 中三个上传 operation 显式声明 `security: [{bearerAuth: []}]`，不再声明
  FC-Sign header。
- 其他所有写请求继续强制 FC-Sign。

## 备选

1. 对 multipart 计算“规范化签名”（排序字段、hash 文件内容）——需要同时改服务端与
   客户端，且引入第二套签名语义，不采用。
2. 让客户端先上传到预签名 URL——需要对象存储与额外服务，超出当前范围。
3. 完全去掉所有写请求的 FC-Sign——影响面过大，不采用。

## 后果

- 上传仍需要有效 access token；传输层由 TLS 保护。FC-Sign 对上传不再提供
  额外的防篡改能力（TLS 已覆盖）。
- 若未来需要上传内容的完整性证明，应增加一个**独立**的
  `Content-SHA256` + 签名字段，而不是复活 body 签名。
- `scripts/contract_lint.py` 不强制上传的 fcSign；路由 parity 测试继续校验路径。
