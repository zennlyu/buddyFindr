# 🐾 BuddyFindr 项目审查报告

> **HISTORICAL — do not use for code navigation.** This review targets the retired Java backend (`ft-backend/`), now at `archived/ft-backend-java/`. Open security items were carried forward to [`../TASK_POOL.md`](../TASK_POOL.md).

> 审查日期：2026-07-25
> 审查范围：`ft-backend/` 后端代码、配置、Docker 部署
> 架构：Spring Boot 3.2 + PostgreSQL + Redis + WebSocket

---

## 📋 项目概况

一个宠物社交应用后端，包含用户管理、宠物管理、走失宠物发布、设备推送、聊天 WebSocket 等模块。
分层架构清晰（Controller → Service → Repository），但存在多个**严重安全和功能缺陷**，部分会导致生产环境直接崩溃或被入侵。

---

## 🔴 P0 — 严重安全 / 功能漏洞（必须立即修复）

### 1. `extractUserIdFromToken` 硬编码返回 `1L` —— 越权访问漏洞（最严重）

**位置**：
- `ft-backend/src/main/java/com/buddyfindr/controller/V1PetController.java:125`
- `ft-backend/src/main/java/com/buddyfindr/controller/V1LostPetController.java:151`
- `ft-backend/src/main/java/com/buddyfindr/controller/V1ConfigController.java:62`

**问题代码**：
```java
private Long extractUserIdFromToken(String token) {
    // 简化处理，实际应该从JWT中解析用户ID
    return 1L;
}
```

**影响**：所有"需要登录"的写操作（增删改宠物、发布/删除走失宠物、收藏、配置等）都把当前用户当成 ID=1。
**任何登录用户都能修改/删除别人的宠物和走失宠物信息**——完全的越权（IDOR）漏洞。

**修复方向**：
- 删除这些 `extractUserIdFromToken` 方法
- 从 `SecurityContextHolder.getContext().getAuthentication().getPrincipal()` 拿到已认证用户
  （`JwtAuthFilter` 已经把 email 放进 `UserDetails` 了）
- 注入 `UserService` 或 `UserRepository`，根据 email 查出真实 userId
- 建议封装一个 `@AuthenticationPrincipal` 参数或自定义 `ArgumentResolver` 统一处理

---

### 2. 密码非空约束 vs 多种无密码注册 —— 注册必定失败

**位置**：
- `ft-backend/src/main/java/com/buddyfindr/entity/User.java:21`
- `ft-backend/src/main/java/com/buddyfindr/service/impl/UserServiceImpl.java`

**问题**：
`User.java` 中 `password` 字段 `nullable = false`：
```java
@Column(nullable = false)
private String password;
```

但以下注册方式**都不设置 password**：
- `registerWithEmail` (邮箱注册)
- `findOrCreateByPhone` (手机号登录)
- `thirdPartyLogin` (第三方登录)

这会在 PostgreSQL 上直接抛 NOT NULL 约束异常，**这三种注册流程全部不可用**。
`changePassword` 里的 `if (user.getPassword() != null)` 暴露了作者知道有问题但没根治。

**修复方向**（二选一）：
1. 把 `password` 改成 `nullable = true`（推荐，适配多登录方式）
2. 给这些注册方式设一个随机密码占位（不推荐，污染语义）

---

### 3. `thirdPartyLogin` 每次登录都创建新账号

**位置**：`ft-backend/src/main/java/com/buddyfindr/service/impl/UserServiceImpl.java:120`

**问题代码**：
```java
String thirdPartyId = "third_" + channel + "_" + thirdAccessToken.substring(0, Math.min(10, thirdAccessToken.length()));
User user = userRepository.findByEmail(thirdPartyId).orElse(null);
```

`thirdAccessToken` 每次登录都不同 → `thirdPartyId` 每次都不同 → 每次第三方登录都创建一个新用户，老账号永远找不回来。

**修复方向**：
- 应该调用第三方平台 API 验证 token 并获取**用户唯一 ID**（Facebook 的 `sub`、Google 的 `sub`）
- 用第三方返回的用户唯一 ID 作为查找键，而不是 token 本身
- 建议给 User 表加 `third_party_id` + `third_party_channel` 复合唯一索引

---

### 4. 密钥硬编码并提交到了仓库

**位置**：`ft-backend/src/main/resources/application.yml`

**问题**：
- `jwt.secret: "buddyfindr_default_secret_key_with_enough_length_for_hmac_sha256_algorithm_security"`
- `signature.secret-key: "6haggb2ys1o216q7nojsptkzn1sasjtu"`

虽然 README 声称"敏感信息已移除"，但这些值仍在 git 历史中。

**修复方向**：
1. **立即轮换所有密钥**（JWT secret、签名 secret、邮箱密码、阿里云密钥等）
2. `application.yml` 删除所有真实密钥，只保留占位符
3. 所有敏感值只从环境变量读取（参考 `application-prod.yml` 的 `${VAR:default}` 写法）
4. 用 `git filter-repo` 或 BFG 清理 git 历史中的密钥

---

## 🟠 P1 — 重要安全 / 功能问题

### 5. WebSocket CORS 完全开放 + Token 走 URL 查询参数

**位置**：
- `ft-backend/src/main/java/com/buddyfindr/config/WebSocketConfig.java:21`
- `ft-backend/src/main/java/com/buddyfindr/ws/ChatWebSocketHandler.java:39`

**问题**：
```java
registry.addHandler(chatWebSocketHandler, "/ws/chat").setAllowedOrigins("*");
```
Token 从 `?token=xxx&petId=yyy` 读取，会进入服务器日志、代理日志、浏览器历史，容易泄露。

**修复方向**：
- 收紧 `setAllowedOrigins` 为具体域名
- Token 改用握手时的 `Sec-WebSocket-Protocol` header 或自定义 header 传递
- 实现 `HandshakeInterceptor` 在握手阶段校验 JWT

---

### 6. 验证码端点无频率限制 —— 短信轰炸 + 费用耗尽

**位置**：`ft-backend/src/main/java/com/buddyfindr/controller/V1UserController.java`
- `POST /v1/sms/send`
- `POST /v1/vcode/login`
- `POST /v1/vcode/reset_user_pwd`

**问题**：无任何限流。攻击者可对任意手机号/邮箱进行短信轰炸，同时消耗阿里云短信费用。

**修复方向**：
- 加 Redis 限流，建议规则：
  - 同一手机号/邮箱：60s 内只能发 1 次
  - 同一手机号/邮箱：每天上限 10 次
  - 同一 IP：每天上限 100 次
- 可用 Spring Security 的 `RateLimiter` 或自己用 Redis 实现

---

### 7. 用户信息接口无权限校验 —— 隐私泄露

**位置**：`ft-backend/src/main/java/com/buddyfindr/controller/V1UserController.java:269`
- `GET /v1/user/{userid}` 任何已登录用户都能查任意用户的 email、手机号、生日

**修复方向**：
- 校验 `userid == 当前登录用户`，否则返回 403
- 或只返回公开字段（如 `name`、`avatar`），隐藏 `email`/`phone`/`birthday`

---

### 8. 缺少输入校验

**位置**：所有 DTO 和控制器

**问题**：`pom.xml` 引入了 `spring-boot-starter-validation`，但**所有 DTO 都没有 `@NotBlank`/`@Email` 等注解，控制器也没用 `@Valid`**。
`SmsLoginDto`、`EmailRegisterDto` 等可以接收任意空值/畸形输入。

**修复方向**：
- 给 DTO 字段加校验注解（`@NotBlank`、`@Email`、`@Size`、`@Pattern` 等）
- 控制器方法参数加 `@Valid`
- 例：`EmailRegisterDto.email` 加 `@Email @NotBlank`

---

## 🟡 P2 — 功能性 Bug

### 9. `findOrCreateByPhone` 把手机号塞进 email 字段

**位置**：`ft-backend/src/main/java/com/buddyfindr/service/impl/UserServiceImpl.java:106`

**问题代码**：
```java
user = User.builder()
    .email(fullPhone) // 暂时用email字段存储手机号
    .phone(fullPhone)
    ...
```

破坏了 email 的语义和唯一约束，会与真实邮箱注册的用户冲突。

**修复方向**：
- 给 User 表加 `phone` 唯一索引
- 用 `phone` 字段查询，不要塞进 email
- email 字段允许为 null

---

### 10. `FileStorageUtil` 路径拼接错误

**位置**：`ft-backend/src/main/java/com/buddyfindr/util/FileStorageUtil.java:22`

**问题代码**：
```java
return "/" + uploadDir + subDir + "/" + fileName;
```

当 `uploadDir = "./uploads/"` 时，返回 `/./uploads/avt/xxx.jpg`——开头 `/` 让路径变成绝对路径，中间还有 `./`。

**修复方向**：
- 用 `Paths.get()` 统一拼接
- 返回相对 web 路径如 `/uploads/avt/xxx.jpg`
- 配置静态资源映射让该路径可访问

---

### 11. `application-prod.yml` 自激活 prod profile

**位置**：`ft-backend/src/main/resources/application-prod.yml:2`

**问题代码**：
```yaml
spring:
  profiles:
    active: prod
```

用 `--spring.profiles.active=local` 启动时它仍会激活 prod，导致配置冲突。

**修复方向**：删掉这两行，profile 由启动参数/环境变量决定。

---

### 12. Dockerfile 引用了不存在的 Maven Wrapper

**位置**：`ft-backend/Dockerfile:7-9`

**问题代码**：
```dockerfile
COPY mvnw .
COPY .mvn .mvn
```

但仓库里**没有 `mvnw` 和 `.mvn` 目录**。Docker 构建会失败。

**修复方向**（二选一）：
1. 提交 Maven Wrapper：在 `ft-backend/` 下运行 `mvn wrapper:wrapper`
2. 改用镜像里的 `mvn`：`RUN mvn clean package -DskipTests`（需基础镜像有 mvn，或换 `maven:3.9-eclipse-temurin-17`）

---

### 13. docker-compose 引用了不存在的 `scripts/init.sql`

**位置**：`docker-compose.yml:12`

**问题代码**：
```yaml
volumes:
  - ./scripts/init.sql:/docker-entrypoint-initdb.d/init.sql
```

`scripts/` 目录不存在，会创建一个空文件/目录挂载，PostgreSQL 不会执行任何初始化 SQL。

**修复方向**：
- 创建 `scripts/init.sql`（创建数据库、扩展等）
- 或删除这个 volume 挂载

---

### 14. `getNearbyLostPets` 不过滤状态

**位置**：`ft-backend/src/main/java/com/buddyfindr/controller/V1LostPetController.java:82`

**问题**：返回半径内所有走失宠物记录，不区分"仍在走失"还是"已找回"。

**修复方向**：给 `LostPet` 加 `status` 字段（`LOST`/`FOUND`/`RETURNED`），查询时过滤 `status = 'LOST'`。

---

## 🟢 P3 — 代码质量 / 架构改进

### 15. `target/` 编译产物被提交进仓库

**问题**：仓库里有完整的 `ft-backend/target/classes/` 目录。

**修复**：在 `ft-backend/.gitignore` 加 `/target/`，然后 `git rm -r --cached target/`。

---

### 16. 控制器和 DTO 重复（死代码）

**问题**：同时存在 `PetController`/`V1PetController`、`PetDto`/`PetV1Dto` 等。非 V1 版本看起来是死代码。

**修复**：确认后删除非 V1 版本，避免混乱。

---

### 17. 响应格式不一致

**问题**：混用 `Map<String,Object>`、`StandardApiResponse`、`ApiResponse`、裸 DTO。

**修复**：统一为一种标准响应包装（建议 `StandardApiResponse`）。

---

### 18. 零测试

**问题**：`spring-boot-starter-test` 已引入但没有一个测试类。

**修复**：至少为 `UserServiceImpl`、`JwtUtil`、`SignatureInterceptor` 写单元测试。

---

### 19. `GlobalExceptionHandler` 把异常 `getMessage()` 直接抛给客户端

**位置**：`ft-backend/src/main/java/com/buddyfindr/common/GlobalExceptionHandler.java:16`

**问题**：可能泄露内部信息（如 SQL 错误、堆栈片段）。

**修复**：生产环境返回通用提示，详细错误只记日志。

---

### 20. `ChatWebSocketHandler` 只按 `petId` 映射 session

**位置**：`ft-backend/src/main/java/com/buddyfindr/ws/ChatWebSocketHandler.java:30`

**问题**：
- `petSessionMap.put(petId, session)` 意味着同一只宠物的多个设备登录会互相覆盖
- 消息没有处理接收方离线的情况（无离线消息队列）

**修复**：
- 改为 `Map<Long, Set<WebSocketSession>>` 支持多设备
- 离线消息存库，上线时推送

---

## ✅ 优先修复清单

| 优先级 | 问题编号 | 问题 | 工作量 |
|--------|---------|------|--------|
| P0 | 1 | `extractUserIdFromToken` 越权 | 小 |
| P0 | 2 | 密码非空约束 vs 无密码注册 | 小 |
| P0 | 3 | `thirdPartyLogin` 每次建新号 | 中 |
| P0 | 4 | 轮换并外置所有密钥 | 小 |
| P1 | 5 | WebSocket token 改走 header | 中 |
| P1 | 6 | 验证码限流 | 中 |
| P1 | 7 | 用户信息接口加权限校验 | 小 |
| P1 | 8 | 输入校验（DTO + `@Valid`） | 中 |
| P2 | 9 | `findOrCreateByPhone` 字段问题 | 小 |
| P2 | 10 | `FileStorageUtil` 路径拼接 | 小 |
| P2 | 11 | `application-prod.yml` 自激活 | 小 |
| P2 | 12 | Dockerfile Maven Wrapper | 小 |
| P2 | 13 | docker-compose init.sql | 小 |
| P2 | 14 | `getNearbyLostPets` 过滤状态 | 小 |
| P3 | 15 | 清理 `target/` | 小 |
| P3 | 16 | 清理死代码 | 小 |
| P3 | 17 | 统一响应格式 | 中 |
| P3 | 18 | 补测试 | 大 |
| P3 | 19 | 异常处理不泄露内部信息 | 小 |
| P3 | 20 | WebSocket 多设备 + 离线消息 | 中 |

---

## 🛠 建议的修复顺序

1. **第一批（P0 安全 + 功能）**：问题 1、2、3、4 —— 这些会让系统不可用或被入侵
2. **第二批（P1 安全）**：问题 5、6、7、8 —— 防止滥用和数据泄露
3. **第三批（P2 Bug）**：问题 9–14 —— 修正功能缺陷
4. **第四批（P3 质量）**：问题 15–20 —— 提升可维护性

每个修复完成后建议运行 `mvn clean compile` 验证编译通过，有条件的话补对应单元测试。
