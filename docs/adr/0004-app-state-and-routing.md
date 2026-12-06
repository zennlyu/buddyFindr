# ADR-0004 · App 状态管理与路由终局

- 状态：**proposed**
- 日期：2026-12-06

## 背景

上一个迁移声称“彻底移除 GetX，采用 provider + go_router”，但事实是：
`provider`/`go_router` 曾声明但**零引用**（治理时已从 pubspec 移除，待迁移时再加回），
App 使用自研 `compat/getx_shim.dart`，151 个文件导入；全局 registry 有 57 个
`Get.put` 但只有 9 个 `Get.delete`。
同时 `UserData` 是上帝对象。治理中已拆除 `BaseData` 与 `UserData` 的 social/position/session 三段，分别成为 `BreedCatalog`/`AppUiState`/`SocialStore`/`LocationService`/`SessionStore`；剩余 pet/collar 两段是下一步。

短期必须先保证 App 能启动（已完成），再收敛状态与路由，不能继续叠加第三套方案。

## 决策（建议）

1. **保留 shim 作为只读过渡层**，禁止新增 shim API 或新的 `Get.put`。
2. 建立单一 `AppState extends ChangeNotifier`（session / pets / collars / locale / conf），
   通过一个 `InheritedNotifier` 暴露；页面用 `AppScope.of(context)`。
3. 路由统一为 `go_router`，路由表只保留一份；删除 `FRoute` 与 shim 导航。
4. 迁移按 feature 分批：login → home → pet → device → chat；每批删除对应 shim 用法。
5. 全部迁移完成后删除 `compat/getx_shim.dart` 与 `provider`/`GetMaterialApp`。

## 备选

- 继续维护 shim：已被证明会累积隐式全局状态与泄漏监听器，不采用。
- 迁移到 Riverpod：团队/代码库没有既有基础，收益不足以抵消迁移成本。

## 后果

- 过渡期两套 API 并存是**受控的**：只允许减少 shim 用法，不允许增加。
- 需要产品确认页面 canonical 版本（重复页面删除，见 `APP-02`）。
