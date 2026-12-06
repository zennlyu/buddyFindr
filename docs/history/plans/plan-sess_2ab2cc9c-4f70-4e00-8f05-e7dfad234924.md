
## P2-P3 依赖现代化 + 本地包清理 — 执行计划

### 当前状态
P1（null-safety 迁移）已完成。pubspec 中的 6 个本地 `path:` 依赖已**功能上替换**为 pub.dev 版本，但本地目录文件仍存在于磁盘上。目前有约 30 个依赖版本过旧、18 个应删除的废弃包、以及需要更新的 `any` 备用版本。

### 策略
按破坏性风险分批执行。**每批 `dart analyze` 必须零 error 后才能进行下一批**。

---

### 批次 1 — 安全版本小升级（无代码变更）
这些版本升级通常不会造成 API 破坏：

| 包 | 当前版本 | 目标版本 |
|---|---|---|
| `cupertino_icons` | ^1.0.2 | ^1.0.6 |
| `oktoast` | ^3.0.0 | ^3.3.1 |
| `flutter_screenutil` | 5.0.1 | ^5.9.0 |
| `fluttertoast` | 8.0.8 | ^8.2.4 |
| `percent_indicator` | ^4.0.1 | ^4.2.3 |
| `shared_preferences` | 2.0.7 | ^2.2.2 |
| `intl` | ^0.17.0 | ^0.19.0 |
| `cached_network_image` | ^3.0.0 | ^3.3.0 |
| `flutter_easyloading` | 3.0.3 | ^3.0.5 |
| `sliding_sheet` | ^0.5.0 | ^0.5.2 |
| `crypto` | ^3.0.1 | ^3.0.3 |
| `google_maps_flutter` | 2.0.6 | ^2.5.0 |
| `geocoding` | ^2.0.5 | ^2.1.1 |

### 批次 2 — 中等破坏性升级（可能需要微调 API）
这些版本有重大跳跃，可能需要小幅代码改动：

| 包 | 当前版本 | 目标版本 | 预计影响 |
|---|---|---|---|
| `image_picker` | ^0.8.4 | ^1.0.4 | 回调签名变更 |
| `carousel_slider` | ^4.0.0 | ^5.0.0 | 构造参数变更 |
| `photo_view` | ^0.13.0 | ^0.15.0 | 属性变更 |
| `permission_handler` | 6.0.0 | ^11.1.0 | **大版本跳跃**，API 重写 |
| `flutter_svg` | 0.22.0 | ^2.0.9 | **大版本跳跃**，API 重写 |
| `flutter_slidable` | 0.6.0 | ^3.0.0 | **大版本跳跃**，API 重写 |
| `share_plus` | 3.0.0 | ^7.2.1 | **大版本跳跃**，API 重写 |
| `connectivity_plus` | 2.0.0 | ^5.0.2 | API 变更 |
| `network_info_plus` | 2.0.0 | ^4.1.0 | API 变更 |
| `webview_flutter` | ^2.0.4 | ^4.4.2 | **大版本跳跃**，API 重写 |
| `image_cropper` | ^1.4.1 | ^5.0.0 | **大版本跳跃**，API 重写 |
| `extended_image` | 3.0.0 | ^8.2.0 | **大版本跳跃**，API 重写 |
| `image_gallery_saver` | ^1.7.1 | ^2.0.3 | API 变更 |

### 批次 3 — 高破坏性升级（需要代码重写）

| 包 | 当前版本 | 目标版本 | 影响 |
|---|---|---|---|
| `dio` | ^4.0.0 | ^5.4.0 | Interceptor/Options API 完全重写 |
| `firebase_core` | 1.3.0 | ^2.24.2 | **大版本跳跃** |
| `firebase_messaging` | ^10.0.0 | ^14.7.10 | **大版本跳跃** |
| `firebase_analytics` | 8.0.0 | ^10.7.4 | **大版本跳跃** |
| `firebase_crashlytics` | 2.0.0 | ^3.4.9 | **大版本跳跃** |
| `firebase_auth` | 2.0.0 | ^4.15.0 | **大版本跳跃** |
| `flutter_local_notifications` | ^6.0.0 | ^16.3.0 | **大版本跳跃** |
| `url_launcher` | any | ^6.2.1 | 修复 `any` 版本 |

### 批次 4 — 包替换（需要代码重写）

| 替换内容 | 当前 | 替换为 | 涉及文件 |
|---|---|---|---|
| 相机 | `camerawesome: 0.3.3` | `camera: ^0.10.5+7` | `take_photo_button.dart`, `album_photo_taking_page.dart` |
| Facebook 登录 | `flutter_facebook_login`（已 stub） | `flutter_facebook_auth: ^6.0.4` | `facebook_util.dart`, stub 文件 |
| 图表 | `charts_painter: any`（待删除） | `fl_chart: ^0.66.0` | `bar_chart.dart`, `setting_pace_page.dart` → **需要完全重写图表 |
| 日期选择器 | `flutter_datetime_picker: any`（待删除） | `flutter_datetime_picker_plus: ^2.2.0`（已存在） | `f_pickers.dart`, `place_logic.dart` |

### 批次 5 — 清理
1. 添加新的开发依赖：`flutter_lints`, `build_runner`, `freezed`, `json_serializable`
2. 添加新包：`pretty_dio_logger`, `freezed_annotation`, `json_annotation`, `google_fonts`, `web_socket_channel`
3. 移除废弃的 `any` 备用版本（~18 个包）
4. 删除本地目录：`animated_splash-1.0.0/`, `flutter_getuuid/`, `flutter_pickers-2.1.9/`, `flutter_datetime_picker-1.5.1/`, `flutter-charts/`, `geolocator/`

### 执行原则
- **每批之间 `dart analyze` 必须零 error**
- **任何批量出现 error 即时修复，不跳过**
- **big bang 替换（fl_chart、camerawesome、facebook）作为独立步骤，每个完成后 analyze**
- **每批提交（可选）**，可回滚
