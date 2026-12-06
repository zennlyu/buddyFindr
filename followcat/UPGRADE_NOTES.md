# Flutter 升级笔记

> 状态：准备中（未执行）。本文档配合 `pubspec.target.yaml` 与 `.gitignore.staged` 使用。
> 执行原则：**小步快跑，每步可编译，每步可回滚。** 不要一次性 `flutter pub get` 全量替换。

---

## 阶段总览

| 阶段 | 内容 | 风险 | 是否需用户确认 |
|---|---|---|---|
| P1 | SDK 升级 + 仓库清理 | 高（150+ 页面 null safety） | ✅ |
| P2 | 依赖现代化（~30 个） | 中 | ❌ |
| P3 | 本地包清理（6 个 path:） | 中 | ❌ |
| P4 | 架构/状态管理 | 高 | ✅ |
| P5 | 网络层重构 | 中 | ❌ |
| P6 | 设备/WS 集成 | 高 | ✅ |
| P7 | 资产清理 | 低 | ❌ |
| P8 | 测试/CI | 低 | ❌ |

---

## P1 — SDK 升级 + 仓库清理（必须用户确认后执行）

### 1.1 SDK 升级
当前：`sdk: ">=2.16.0 <3.0.0"` (Dart 2 / Flutter 2.x)
目标：`sdk: ">=3.4.0 <4.0.0"` (Dart 3 / Flutter 3.22+)

**步骤：**
1. 安装/切换 Flutter 3.22+ stable：`flutter channel stable && flutter upgrade`
2. `cd followcat`
3. `dart migrate --apply`（自动 null safety 迁移；可能需要多次运行解决冲突）
4. 改 `pubspec.yaml` 的 environment.sdk
5. `flutter clean && flutter pub get`
6. `flutter analyze` —— 必须零 error 才能 commit

**已知破坏性变更：**
- Sound null safety 强制启用（150+ 页面需全部 null-safe）
- `Records` / `Patterns` 是新增，不破坏旧代码
- `GetMaterialApp.getPages` 仍兼容 GetX 4.6.6
- Dio 4→5 的 Interceptor API 变更（P2 处理）

### 1.2 仓库清理（删除已提交的产物）
```bash
cd followcat

# 应用新 .gitignore
cp .gitignore.staged .gitignore

# 从 git 索引移除（不删本地文件）
git rm -r --cached build/
git rm -r --cached backup/
git rm --cached error.txt
git rm --cached followcatbackup.iml
git rm -r --cached android/app/release/
git rm -r --cached android/app/keystore/
git rm -r --cached android/app/google-services.json
git rm -r --cached ios/Pods/
git rm -r --cached ios/Flutter/Flutter.framework 2>/dev/null || true

# 删除本地无用文件（确认后）
rm -rf build/ backup/ error.txt followcatbackup.iml android/app/release/

# 验证
flutter analyze
git status
```

**⚠️ 风险：**
- `followcat.jks` keystore 删除后无法给同名应用签名上架（需重新生成或从 CI 注入）
- `google-services.json` 需从 Firebase Console 重新下载，放 CI 作 secret

---

## P2 — 依赖现代化

按 `pubspec.target.yaml` 分批升级，**每批 `flutter analyze` 通过再下一批**。

### 批次顺序（按破坏性程度排序）

**批次 1 — 无破坏性升级**
```yaml
shared_preferences: ^2.2.2      # was 2.0.7
intl: ^0.19.0                    # was ^0.17.0
date_format: ^2.0.7              # was ^1.0.6
cupertino_icons: ^1.0.6          # was ^1.0.2
event_bus: ^2.0.0               # unchanged
oktoast: ^3.3.1                  # was ^3.0.0
flutter_screenutil: ^5.9.0       # was 5.0.1
flutter_svg: ^2.0.9             # was 0.22.0
```

**批次 2 — 中等破坏性**
```yaml
image_picker: ^1.0.4             # was ^0.8.4
cached_network_image: ^3.3.0    # was ^3.0.0
photo_view: ^0.15.0             # was ^0.13.0
percent_indicator: ^4.2.3       # was ^4.0.1
permission_handler: ^11.1.0     # was 6.0.0 ⚠️ API 变更
carousel_slider: ^5.0.0         # was ^4.0.0
```

**批次 3 — 高破坏性（API 重写）**
```yaml
dio: ^5.4.0                     # was ^4.0.0 ⚠️ Interceptor/Options API 变更
google_sign_in: ^6.2.1          # was ^4.5.1 ⚠️ API 重写
firebase_messaging: ^14.7.10    # was ^10.0.0 ⚠️ API 重写
firebase_auth: ^4.15.0          # was 2.0.0 ⚠️ API 重写
```

**批次 4 — 替换废弃包**
```yaml
# 移除：flutter_facebook_login: ^3.0.0  (废弃)
# 替换为：
flutter_facebook_auth: ^6.0.4

# 移除：camerawesome: 0.3.3  (过老)
# 替换为：
camera: ^0.10.5+7
```

**批次 5 — Firebase 全家桶**
```yaml
firebase_core: ^2.24.2          # was 1.3.0
firebase_analytics: ^10.7.4    # was 8.0.0
firebase_crashlytics: ^3.4.9   # was 2.0.0
```

---

## P3 — 本地包清理（6 个 path: 依赖）

| 本地包 | 当前 path | 目标 | 处置 |
|---|---|---|---|
| animated_splash | `animated_splash-1.0.0/` | `flutter_native_splash ^2.3.6` | 删本地目录，用 pub.dev |
| flutter_getuuid | `flutter_getuuid/` | `device_info_plus ^9.1.2` | 删本地目录，用 pub.dev |
| flutter_pickers | `flutter_pickers-2.1.9/` | `flutter_pickers ^2.1.9` (pub.dev) | 删本地目录，直接用 pub.dev |
| flutter_datetime_picker | `flutter_datetime_picker-1.5.1/` | `flutter_datetime_picker_plus ^2.2.0` | 删本地目录，换 plus 版 |
| charts_painter | `flutter-charts/` | `fl_chart ^0.66.0` | 删本地目录，换库（需重写图表代码） |
| geolocator | `geolocator/` | `geolocator ^11.0.0` (pub.dev) | 删本地目录，用 pub.dev |

**执行：**
1. 改 pubspec：移除 `path:` 行，加 pub.dev 版本
2. `flutter pub get`
3. **搜索代码引用并逐个修复：**
   ```bash
   grep -rn "package:animated_splash" lib/
   grep -rn "package:flutter_getuuid" lib/
   grep -rn "package:flutter_pickers" lib/
   grep -rn "package:flutter_datetime_picker" lib/
   grep -rn "package:charts_painter" lib/
   grep -rn "package:geolocator" lib/
   ```
4. 每个包引用修复后 `flutter analyze` 必须通过
5. 删除本地包目录（最后一步，确认无引用后）

**⚠️ charts_painter → fl_chart 迁移：** API 完全不同，需重写图表 widget。先 grep 找出所有用 charts_painter 的文件，逐个重写。

---

## P4 — 架构/状态管理（需用户确认）

**⚠️ 决策变更（2026-07-25）：GetX 必须移除。** GetX 作者已弃坑，且深度耦合难以维护。改用 **provider**（Flutter 团队官方维护，基于 InheritedWidget）+ **go_router**（Flutter 团队官方维护）替代。

**目标：** 完全移除 GetX，所有状态管理用 provider，路由用 go_router。

### 4.1 路由迁移（GetMaterialApp → go_router）
当前 `main.dart` 用 `GetMaterialApp(getPages: FRoute.getPages)`。迁移到 `go_router`：

```dart
// 旧（GetX）
GetMaterialApp(
  initialRoute: FRoute.splash,
  getPages: FRoute.getPages,
  ...
)

// 新（go_router）
MaterialApp.router(
  routerConfig: appRouter,  // GoRouter 实例
  ...
)
```

`go_router` 配置在 `core/router/app_router.dart`，把原 `FRoute.getPages` 列表转成 `GoRoute` 树。支持嵌套路由、ShellRoute（用于带 bottom nav 的主框架）。

### 4.2 状态管理迁移（GetxController → ChangeNotifier + provider）
当前 150+ 页面用 `*_logic.dart`（继承 `GetxController`）。迁移模式：

```dart
// 旧（GetX）
class LoginLogic extends GetxController {
  final email = ''.obs;
  final password = ''.obs;
  void login() { ... }
}
// 页面里：final logic = Get.find<LoginLogic>();

// 新（provider + ChangeNotifier）
class LoginViewModel extends ChangeNotifier {
  String _email = '';
  String _password = '';
  String get email => _email;
  String get password => _password;
  
  void setEmail(String v) { _email = v; notifyListeners(); }
  void setPassword(String v) { _password = v; notifyListeners(); }
  
  Future<void> login() async { ... notifyListeners(); }
}
// 页面里：context.read<LoginViewModel>() 或 Provider.of<LoginViewModel>(context)
```

**迁移原则：**
1. **不一次性全盘重写**——按 feature 域逐个迁移（顺序见下）
2. **迁移期间双结构并存**：未迁移的页面仍用 GetX（`get` 包暂留），已迁移的用 provider
3. **每迁完一个 feature**：删除该 feature 下所有 `*_logic.dart`，`flutter analyze` 通过才 commit
4. **全部 feature 迁完后**：从 pubspec 移除 `get` 依赖，删除 `GetMaterialApp`，彻底清除 GetX

### 4.3 依赖管理迁移（Get.find → Provider）
当前用 `Get.put()` / `Get.find()` 做依赖注入。迁移到 provider：
- 全局单例（如 `StorageManager`、`UserData`、`FirebaseUtil`）→ `MultiProvider` 在 `app.dart` 顶层注入
- 页面级 ViewModel → 在页面 widget 树用 `ChangeNotifierProvider` 注入

### 4.4 其他 GetX 功能替代
| GetX 功能 | 替代方案 |
|---|---|
| `Get.to()` / `Get.off()` / `Get.until()` | `context.push()` / `context.go()` / `context.pop()`（go_router） |
| `Get.snackbar()` / `Get.dialog()` | `ScaffoldMessenger.of(context).showSnackBar()` / `showDialog()` |
| `Get.find<T>()` | `context.read<T>()` / `Provider.of<T>(context)` |
| `.obs` 响应式变量 | `ChangeNotifier` + `notifyListeners()` |
| `Get.put()` | `MultiProvider` / `ChangeNotifierProvider` |
| `GetMaterialApp` | `MaterialApp.router(routerConfig: ...)` |
| `Translations` 国际化 | `flutter_localizations` + `.arb` 文件（官方方案） |
| `GetUtils.isEmail()` 等工具 | `String` 扩展或 `validators` 包 |

### 4.5 Feature 迁移顺序（按复杂度递增）
1. **auth** — 最简单，纯表单 + 网络调用
2. **profile** — 简单 CRUD
3. **pet** — 中等，列表 + 详情 + 表单
4. **lost** — 中等，含地图标记
5. **device** — 最复杂，BLE/UDP/GPS/拍照
6. **social** — 简单
7. **chat** — 复杂，WS
8. **map** — 复杂，聚合
9. **scan** — 简单

每个 feature 迁移步骤：
1. 在 `features/xxx/` 下创建 data/domain/presentation 目录
2. 把 `page/xxx_logic.dart` 的逻辑迁到 `features/xxx/presentation/xxx_view_model.dart`（继承 `ChangeNotifier`）
3. UI 迁到 `features/xxx/presentation/pages/`
4. 用 `ChangeNotifierProvider` 注入 ViewModel
5. 路由更新到 `go_router` 配置
6. 删除旧 `page/xxx_*.dart`
7. `flutter analyze` + 冒烟测试
8. commit

---

## P5 — 网络层重构

`network/` → `core/network/`：
- `ApiClient` 接口按模块拆：`AuthApi`、`PetApi`、`LostApi`、`DeviceApi`、`SocialApi`、`UploadApi`
- 模型用 `freezed + json_serializable` 生成
- 拦截器链：`AuthInterceptor`(Bearer + 401 refresh) → `SignInterceptor`(FC-Sign) → `LogInterceptor` → `ErrorInterceptor`

**⚠️ 安全（P0）：** `f_service.dart` 里硬编码的签名密钥 `<REDACTED — rotate and inject via SIGN_SECRET>` 与微信/QQ/微博 AppId 必须移除。签名改为后端网关侧或服务端互信；AppId 走构建期注入（`--dart-define`）。

---

## P6 — 设备/WS 集成（需用户确认）

- BLE 配网、UDP hotspot：移入 `features/device/ble/` 与 `features/device/udp/`
- `websocket_manager.dart` + `hotspot_socket_manager.dart` 合并到 `core/ws/`
- 后台定位：`flutter_background_service` + `geolocator` 前台服务
- 配套新后端的 WS 协议（token 走 header，非 URL）

---

## 验收检查点

每个阶段完成后必须通过：
1. `flutter analyze` —— 零 error
2. `dart format --set-exit-if-changed lib/ test/`
3. `flutter test`（P8 后）
4. `flutter build apk --debug` 和 `flutter build ios --debug --no-codesign`
5. 手动冒烟测试：登录、宠物列表、地图、聊天、设备绑定
