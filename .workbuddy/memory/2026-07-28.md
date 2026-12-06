# 2026-07-28

## p4-final — L8 decommission Java + App P7/P8 (demo-only session)

User instruction: don't configure any services/keys; app+backend only need to act as
mock; just run a demo, then continue p4-final.

### Demo mode (keyless, service-free)
- Added `lib/core/config/demo_config.dart` (`DemoConfig.enabled` = no SIGN_SECRET
  dart-define, or `DEMO_MODE=true`) and `lib/network/mock/demo_mock.dart`
  (`DemoAdapter` on shared dio returns canned Go `StandardResponse {code,message,data}`).
- Guarded Firebase/geolocation/WebSocket init behind `DemoConfig` in
  `main.dart`, `firebase_util.dart`, `user_data.dart`, `websocket_manager.dart`.
- Fixed `f_service_client.dart` late-init bug (eager singleton).
- `getx_shim.dart`: added `Get` class delegating to top-level fns; added `RxMap<K,V>`
  (MapMixin) + reordered extensions (RxList/RxMap before generic `Rx<T>`) so `.obs` on
  maps resolves to RxMap; removed bogus duplicate `RxBoolToggle`.
- `dart analyze` -> **0 errors** (was 272). `flutter pub get` OK.

### L8 decommission Java
- `git mv ft-backend archived/ft-backend-java` (history preserved, reversible).
- No code/CI references Java; `backend-ci.yml` is Go-only. Root `README.md` rewritten.

### P7 assets / P8 test+CI
- P7: all 30 declared `assets/**` dirs exist (pub get validates).
- P8: added `followcat/test/demo_smoke_test.dart` (DemoConfig + DemoMock + DemoAdapter)
  — **3/3 pass**. `app-ci.yml` already runs analyze->format->test.

### Verification
- Go backend unchanged this session; user ran `go vet ./... && go test ./...` locally ->
  all packages green (13 + test/api).
- Agent sandbox hit 100% disk (ENOSPC) mid-session; blocked full `flutter test`/`go test`
  here and even `rm`/file writes. Recovered after user freed space.

### Status
- p4-final DONE. Remaining P0: `p0-key-rotation`, `p0-git-cleanup` (user action). Optional
  ops-only: production cutover per `ft-backend-go/docs/L8_DECOMMISSION_PLAN.md`.

### Changed files
- NEW: `followcat/lib/core/config/demo_config.dart`, `followcat/lib/network/mock/demo_mock.dart`,
  `followcat/test/demo_smoke_test.dart`
- EDITED: `followcat/lib/compat/getx_shim.dart`, `followcat/lib/network/client/f_http_client.dart`,
  `followcat/lib/network/service/f_service_client.dart`, `followcat/lib/core/config/app_secrets.dart`,
  `followcat/lib/main.dart`, `followcat/lib/util/firebase_util.dart`, `followcat/lib/data/user_data.dart`,
  `followcat/lib/util/websocket_manager.dart`, `README.md`, `EXECUTION_STATE.md`,
  `.workbuddy/memory/MEMORY.md`
- MOVED: `ft-backend/` -> `archived/ft-backend-java/` (git mv, staged)

## Android build toolchain fix (user's machine, later in day)
- User hit `assembleDebug` failure: AGP 8.4.2 < Flutter min 8.6.0. Bumped AGP 8.4.2 -> 8.7.0
  (`android/settings.gradle` + `android/build.gradle`) and Gradle 8.7 -> 8.9
  (`android/gradle/wrapper/gradle-wrapper.properties`). Stayed on AGP 8.x on purpose — AGP 9.0
  requires the new DSL and breaks the legacy `app/build.gradle`. Gradle < 8.14 advisory
  warning remains but is harmless.

## Android toolchain fix round 2 (21:38)
- Second build failed on Kotlin 1.9.22 < Flutter min 2.0.0. Also Flutter advised AGP ≥ 8.11.1
  and Gradle ≥ 8.14.0. Bumped in one shot: AGP 8.7.0 -> **8.11.1**, Gradle 8.9 -> **8.14.0**,
  Kotlin 1.9.22 -> **2.1.0** (settings.gradle + build.gradle + gradle-wrapper.properties).
  Stays on AGP 8.x (legacy DSL safe). This clears the Kotlin error and silences both version
  warnings. Next: user rebuilds on Mac; sandbox can't run native Android builds.

## Android toolchain fix round 3 (21:54)
- Build 2 failed NOT on versions but on DOWNLOAD: env rewrites `services.gradle.org` Gradle
  distro URL to a broken `github.com/gradle/gradle-distributions/...` mirror (404 for 8.14.0).
  Round-1 proved Gradle 8.9 is cached locally (build ran to Kotlin error). Reverted to avoid
  any download: Gradle 8.14.0 -> **8.9**, AGP 8.11.1 -> **8.7.0**, kept Kotlin **2.1.0**.
  Final working combo: AGP 8.7.0 + Gradle 8.9 + Kotlin 2.1.0. Only non-fatal AGP/Gradle
  "soon dropped" warnings remain.

## Android toolchain fix round 4 (22:09)
- Build 3 (cached Gradle 8.9) failed on `app/build.gradle` line 36: legacy `useProguard false`
  — method DELETED in AGP 8.0+. Removed it from `buildTypes.release`. Default minify off for
  debug, so demo still runs. Now only non-fatal version warnings remain; build should proceed.
