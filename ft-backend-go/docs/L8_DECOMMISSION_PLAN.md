# 后端 Java → Go 迁移：下线计划（L8）

> 状态：准备文档，尚未执行。需用户确认后执行切流。

---

## 前提条件

1. ✅ Go 后端 L0-L7 全部完成，`go test -race` 通过
2. ✅ OpenAPI 契约 `api/openapi.yaml` 已生成
3. ⏳ 需部署 Go 后端到测试环境
4. ⏳ 需运行 Postman 契约回归测试
5. ⏳ 需用户确认开始切流

---

## 绞杀者模式切流

在旧 Java 后端前部署反向代理（nginx/traefik），按路由逐步把流量切到新 Go 服务。

### 切流顺序（由易到难）

| 批次 | 路由 | 旧 Java | 新 Go | 灰度 | 回滚 |
|---|---|---|---|---|---|
| 1 | `GET /v1/zones`、`/v1/breeds` | ✓ | 5%→50%→100% | 观察 1h | 切回 Java |
| 2 | 认证（login/register/vcode） | ✓ | 5%→50%→100% | 观察 2h | 切回 Java |
| 3 | 用户/配置/上传 | ✓ | 5%→50%→100% | 观察 4h | 切回 Java |
| 4 | 宠物/走失 | ✓ | 5%→50%→100% | 观察 4h | 切回 Java |
| 5 | 设备/社交 | ✓ | 5%→50%→100% | 观察 4h | 切回 Java |
| 6 | WebSocket（chat/notify） | ✓ | 5%→50%→100% | 观察 8h | 切回 Java |
| 7 | 全量切流 + 下线 Java | ✗ | 100% | 观察 24h | 不可回滚 |

### 回滚策略

- 切流期间共用旧数据库，Go 代码只读旧表（schema 兼容期）
- schema 变更用 `golang-migrate` 向前兼容（加列 nullable，不删列）
- 保留旧 Java 可回退，直到全量切流 24h 无问题后下线

---

## 部署步骤

### 1. 部署 Go 后端到测试环境

```bash
cd ft-backend-go

# 配置环境变量
cp .env.example .env
# 编辑 .env 填入真实密钥

# 启动基础设施
cd deploy && docker-compose up -d postgres redis

# 运行迁移
go run ./cmd/migrate up

# 启动 API
go run ./cmd/api
```

### 2. 契约回归测试

用 `ft-backend/BuddyFindr-API-Collection.postman_collection.json` 对 Go 后端运行 Postman 测试。

### 3. 灰度切流

配置 nginx 反向代理：

```nginx
upstream java_backend { server old-java:8080; }
upstream go_backend { server go-api:8080; }

# 灰度 5% 流量到 Go
split_clients "${remote_addr}${http_user_agent}" $backend {
    5%  go_backend;
    *   java_backend;
}

server {
    location /v1/ {
        proxy_pass http://$backend;
    }
}
```

### 4. 监控指标

- 错误率（5xx）
- P99 延迟
- WebSocket 连接数
- 数据库连接池使用率

---

## 下线 Java 后端

全量切流 24h 无问题后：

1. 停止 Java 后端服务
2. 归档 `ft-backend/` 代码（标记为 `archived/`）
3. 从 CI/CD 移除 Java 构建管道
4. 清理旧 Java 的 Docker 镜像
5. 更新文档，标注迁移完成日期
