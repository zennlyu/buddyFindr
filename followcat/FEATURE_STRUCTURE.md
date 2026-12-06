# Flutter 目标目录结构（features-first clean architecture）

> 状态：目标蓝图，尚未执行。配合 `UPGRADE_NOTES.md` 的 P4 阶段使用。
> 迁移原则：**一次迁一个 feature 域**，不一次性全盘重写。先 auth/profile（最简单），再 pet/lost，最后 device/chat（最复杂）。
>
> **⚠️ 架构决策（2026-07-25）：GetX 必须完全移除。** 作者已弃坑。状态管理改用 **provider**（Flutter 团队官方），路由用 **go_router**（Flutter 团队官方）。所有 `*_logic.dart`（GetxController）迁移为 `*_view_model.dart`（ChangeNotifier）。

---

## 当前结构（问题）

```
lib/
├── base_widget/      # 33 个 dart 文件，扁平，与 page/ 职责混乱
├── common/           # 4 个文件
├── data/             # 全局状态，混入业务
├── generated_plugin_registrant.dart
├── main.dart
├── model/            # 18 个文件，扁平
├── network/          # 9 个文件，含 service/composer 混杂
├── page/             # 154 个 dart 文件！扁平，*_logic.dart + *_page.dart 混在一起
└── util/             # 14 个文件
```

问题：`page/` 下 154 个文件扁平铺开，功能未分组；`base_widget/` 与 `page/` 职责混乱；`network/` 里 service 与 composer 混杂；data 层混入业务状态。

---

## 目标结构（features-first）

```
lib/
├── main.dart                         # 仅 bootstrap + runApp
├── app.dart                          # MaterialApp.router 装配（go_router）、主题、l10n
│
├── core/                             # 跨 feature 的基础设施
│   ├── network/
│   │   ├── api_client.dart           # dio 实例 + 拦截器链装配
│   │   ├── interceptors/
│   │   │   ├── auth_interceptor.dart    # Bearer + 401 auto refresh
│   │   │   ├── sign_interceptor.dart    # FC-Sign = hex(hmac_md5(secret, body))
│   │   │   ├── log_interceptor.dart
│   │   │   └── error_interceptor.dart
│   │   ├── api/                      # 按后端模块拆接口
│   │   │   ├── auth_api.dart
│   │   │   ├── pet_api.dart
│   │   │   ├── lost_api.dart
│   │   │   ├── device_api.dart
│   │   │   ├── social_api.dart
│   │   │   └── upload_api.dart
│   │   └── exceptions.dart
│   ├── ws/
│   │   ├── ws_manager.dart           # 统一 WS（chat + notify）：重连、心跳、多设备
│   │   └── offline_queue.dart
│   ├── storage/
│   │   └── storage_manager.dart      # SharedPreferences / secure_storage 封装
│   ├── error/
│   │   └── app_error.dart
│   ├── theme/
│   │   └── theme.dart
│   ├── l10n/
│   │   └── language.dart
│   ├── router/
│   │   └── app_router.dart           # go_router 配置
│   └── util/
│       ├── f_device.dart
│       ├── f_route.dart
│       ├── permission.dart
│       └── date_time.dart
│
├── data/
│   ├── models/                       # freezed + json_serializable 生成
│   │   ├── user_model.dart
│   │   ├── pet_model.dart
│   │   ├── lost_pet_model.dart
│   │   ├── collar_model.dart
│   │   ├── breed_model.dart
│   │   └── ...
│   └── repositories/                 # 各 feature 的 repository 实现
│       ├── auth_repository.dart
│       ├── pet_repository.dart
│       └── ...
│
├── features/                         # 每个 feature 自包含
│   ├── auth/                         # 迁移优先级 1（最简单）
│   │   ├── data/
│   │   │   └── auth_remote_source.dart
│   │   ├── domain/
│   │   │   └── auth_service.dart     # 或 GetX logic
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── login_page.dart
│   │       │   ├── register_page.dart
│   │       │   └── vcode_page.dart
│   │       └── widgets/
│   │
│   ├── profile/                      # 迁移优先级 2
│   ├── pet/                          # 迁移优先级 3
│   ├── lost/                         # 迁移优先级 4（发布、附近、收藏、详情）
│   ├── device/                       # 迁移优先级 5（最复杂：BLE/UDP/GPS/拍照/设置）
│   │   ├── ble/
│   │   ├── udp/
│   │   ├── gps/
│   │   └── presentation/
│   ├── social/                       # 迁移优先级 6（follow/block）
│   ├── chat/                         # 迁移优先级 7（WS 聊天、官方消息）
│   ├── map/                          # 迁移优先级 8（地图、聚合、附近）
│   └── scan/                         # 迁移优先级 9（扫码、web 页）
│
└── shared/                           # 跨 feature 复用 widget（原 base_widget 清理后精华）
    ├── widgets/
    │   ├── f_tips.dart
    │   ├── f_button.dart
    │   └── ...
    └── layouts/
```

---

## 迁移策略

### 原则
1. **每个 feature 独立迁移**，不一次性全盘重写
2. **迁移期间双结构并存**：旧 `page/xxx_logic.dart` 与新 `features/xxx/` 同时存在，新代码用新结构，旧代码暂留
3. **每迁完一个 feature**：删除对应的旧 `page/xxx_*.dart`，`flutter analyze` 通过才 commit
4. **状态管理**：所有 feature 用 **provider**（ChangeNotifier），彻底移除 GetX。无新旧并存——迁移一个 feature 就删除该 feature 的所有 `*_logic.dart`

### 迁移顺序（按复杂度递增）
1. **auth** — 最简单，纯表单 + 网络调用
2. **profile** — 简单 CRUD
3. **pet** — 中等，列表 + 详情 + 表单
4. **lost** — 中等，含地图标记
5. **device** — 最复杂，BLE/UDP/GPS/拍照
6. **social** — 简单
7. **chat** — 复杂，WS
8. **map** — 复杂，聚合
9. **scan** — 简单

### 单 feature 迁移步骤（以 auth 为例）
1. 在 `features/auth/` 下创建 data/domain/presentation 目录
2. 把 `page/login_*.dart`、`page/register_*.dart`、`page/vcode_*.dart` 的逻辑迁到 `features/auth/presentation/login_view_model.dart`（继承 `ChangeNotifier`，替代 GetxController）
3. UI 迁到 `features/auth/presentation/pages/`，用 `ChangeNotifierProvider` 注入 ViewModel
4. 数据源用新的 `core/network/api/auth_api.dart`
5. 路由在 `core/router/app_router.dart`（go_router）中注册
6. 删除旧 `page/login_*.dart` 等
7. `flutter analyze` + 冒烟测试
8. commit

---

## base_widget/ 处理

当前 33 个文件。处置原则：
- **真正复用的**（如 `f_tips.dart`、通用按钮）→ 迁到 `shared/widgets/`
- **只某 feature 用的** → 迁到对应 `features/xxx/presentation/widgets/`
- **死代码** → 删除

需逐个文件判断，`grep -rn "import.*base_widget" lib/` 找引用再决定。
