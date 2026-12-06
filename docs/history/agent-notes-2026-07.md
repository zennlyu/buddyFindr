# FurTrax — long-term project notes

> **HISTORICAL — distilled from an agent session memory (2026-07-28).** Tooling gotchas are still useful; task state is superseded.

## Project
BuddyFindr / FurTrax pet social + GPS-tracking app. Strangler-fig migration:
- Backend: Java Spring Boot → Go (`ft-backend-go/`), consumed via `api/openapi.yaml`
  (StandardResponse envelope `{code,message,data}`, FC-Sign HMAC-MD5 on writes,
  Bearer auth). Go L0–L8 + 105 HTTP integration tests all green (verified 2026-07-28:
  `go vet ./... && go test ./...` all pass on user's machine).
- **Java backend DECOMMISSIONED 2026-07-28** and archived at `archived/ft-backend-java/`
  via `git mv` (history preserved, reversible). No code/CI references it; `backend-ci.yml`
  is Go-only. Root `README.md` updated to reflect Go active + Java archived + demo mode.
- App: Flutter (`followcat/`), Dart 3 / Flutter 3.x. p1-app-p1 (Dart3+null-safety),
  p2-app-p2p3 (dep modernization), p3-app-p4p6 (GetX removal + network + WS), and
  p4-final (Java decommission + P7 assets + P8 test/CI) all DONE.

## Key conventions / decisions
- **GetX fully removed (2026-07-28).** Replaced by `lib/compat/getx_shim.dart`, a
  zero-dependency self-owned compat layer (Rx/ValueNotifier, Obx, GetxController→
  ChangeNotifier, GetBuilder, Translations/.tr, GetPage/GetMaterialApp, Get facade
  → Nav). Do NOT re-add `get`. New code uses `provider` + `go_router`; delete the
  shim once all pages are migrated and it is no longer imported anywhere.
  ⚠️ **Shim gotcha**: the `Get` facade MUST be **top-level** declarations, NOT `static`
  methods of `class Get` — callers do `import ... as Get; Get.put(...)` (prefix+method),
  which only resolves to top-level symbols. Also `Get.arguments` must be `dynamic`
  (not `Object?`) or every `Get.arguments[..]` fails. `GetBuilder` needs `tag`,
  `snackbar` needs `icon`, `back` needs NAMED `result:`.
- **Secrets** live in `lib/core/config/app_secrets.dart`, injected at build time via
  `--dart-define` (SIGN_SECRET, WECHAT_APP_ID, WECHAT_SECRET, QQ_APP_ID, WB_APP_ID).
  No hardcoded secrets in source. FC-Sign signing lives in `lib/core/util/fc_sign.dart`.
- **Network**: `FComposer.compose` + `FRequestCallback` unwrap the Go StandardResponse
  envelope; `SignInterceptor` (FC-Sign) and `AuthInterceptor` (Bearer + 401 refresh)
  live in `lib/network/interceptor/api_interceptors.dart`. Base URL via
  `FServiceConfig` (`API_BASE_URL` / `API_USE_HTTPS` dart-defines).
- **WS**: `lib/util/websocket_manager.dart` uses `web_socket_channel`; token goes in the
  `Authorization` header at upgrade (NOT URL/body) for both `/v1/chat/ws` and
  `/v1/notify/ws`. Multi-device + offline push are server-side (Go hub keys
  userID→Set[conn]).
- **Keyless DEMO mode (active running mode, 2026-07-28).** `lib/core/config/demo_config.dart`:
  `DemoConfig.enabled` is true when no `SIGN_SECRET` dart-define is supplied (or forced via
  `DEMO_MODE=true`). In demo mode: Firebase/geolocation/WebSocket init are all guarded out;
  the shared dio `HttpClientAdapter` is swapped to `DemoAdapter` (`lib/network/mock/demo_mock.dart`)
  which returns canned Go `StandardResponse {code,message,data}` envelopes for known paths,
  so the full `FComposer → FRequestCallback.parse` pipeline runs offline. App builds & runs
  with NO backend/secrets/keys. Smoke test: `followcat/test/demo_smoke_test.dart` (3/3 pass).

## Blocked / needs user
- `p0-key-rotation` (rotate JWT/sign secrets externally) — irreversible, user action.
- `p0-git-cleanup` (purge apk/jks/target/backup from history) — irreversible, needs confirm.
- `p4-final`: **DONE 2026-07-28** (Java archived, Go-only CI, README updated, P7 assets
  verified, P8 demo smoke test added + passing). Remaining only: optional production cutover
  (nginx gray-release / Postman contract / 24h observe) per `ft-backend-go/docs/L8_DECOMMISSION_PLAN.md`
  — that is an ops action on the deploy env, not repo work.

## Tooling gotchas
- **Counting analyzer errors**: `dart analyze` output formats errors as
  `error • ...` where `•` is U+2022 — `grep "error •"` (with a normal bullet) silently
  matches NOTHING → false "0 errors". Always verify with
  `dart analyze --format=machine | grep -cE '^ERROR\|'` (severity is the first field,
  `|`-separated). This bit us once and hid 93 real compile errors.
- **Native macOS/iOS builds in this agent sandbox are blocked** by `sandbox-exec`
  (`posix_spawn: Operation not permitted`) inside `xcodebuild`/SPM. Web build also fails
  on mobile-only plugins (win32/dart:ffi, google_maps_cluster_manager collision) — that
  app is mobile-first, not web. Verify mobile compilation via `flutter analyze` (clean)
  and let the user run `flutter build`/`run` on their own Mac.
- **Agent sandbox hit 100% disk (ENOSPC) on 2026-07-28.** Symptom: even `rm`, `go test`,
  and `dart analyze`→file writes fail with "no space left on device" (the safe-delete
  wrapper and Go's temp build dir both need temp space). Flutter also cannot write its
  engine stamp (`bin/cache/engine.realm`). Recovery: user freed disk on their Mac (sandbox
  later showed 38Gi free). Lesson: when the sandbox reports ENOSPC, do NOT retry builds —
  tell the user to free space; verification (`go test`, `flutter test`) is best run on the
  user's own machine. The user successfully ran `go vet ./... && go test ./...` locally.
- **Android build toolchain (user's machine)**: Final working combo = **AGP 8.7.0 + Gradle 8.9
  + Kotlin 2.1.0** (settings.gradle + build.gradle + gradle-wrapper.properties). Why 8.9 not
  8.14: the user's NETWORK rewrites `services.gradle.org` Gradle-distribution downloads to a
  broken `github.com/gradle/gradle-distributions/...` mirror that 404s for 8.14.0; Gradle 8.9
  is already in the local GRADLE_USER_HOME cache so it builds with NO download. Stay on AGP 8.x
  (AGP 9.0 needs new DSL, breaks legacy `app/build.gradle`). AGP 8.7.0 requires Gradle ≥ 8.9;
  Kotlin ≥ 2.0.0 required by Flutter. Advisory warnings about AGP/Gradle being "soon dropped"
  remain but are non-fatal. Keep `settings.gradle` + `build.gradle` AGP/Kotlin versions in sync.
  Also removed legacy `useProguard false` from `app/build.gradle` `buildTypes.release` — the
  method was DELETED in AGP 8.0+ (caused "Could not find method useProguard()"). Default
  minify is off for debug builds, so no replacement needed for the demo.
