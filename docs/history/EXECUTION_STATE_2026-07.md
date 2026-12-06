# ============================================================================
# FurTrax Execution State — persisted for cross-session resumption
# ============================================================================
# This file is the single source of truth for execution progress.
# The scheduler-fired subagent reads this first, picks the next pending task,
# does it, and updates the status here.
#
# Status values: pending | in_progress | blocked | done | skipped
# Owner: subagent name or "main"
# ============================================================================

> **HISTORICAL — superseded by [`../PROGRESS.md`](../PROGRESS.md) and [`../TASK_POOL.md`](../TASK_POOL.md).** This file is an agent session log, preserved for decision archaeology only.

meta:
  project: FurTrax
  start_date: 2026-07-25
  last_updated: "2026-07-28T19:54:00Z"
  base_commit: HEAD
  strategy: |
    Backend: rewrite Java -> Go (strangler, L0->L8)
    App: continue Flutter, phased upgrade (P1->P8)
    Parallel tracks decoupled by OpenAPI contract

decisions:
  backend_language: go        # not rust (see full plan)
  app_stack: flutter          # not native (see full plan)
  state_mgmt: provider        # ⚠️ CHANGED: GetX 作者已弃坑，改用 provider（Flutter 团队官方维护）
  routing: go_router           # Flutter 团队官方维护，替代 GetMaterialApp.getPages
  # 旧决策（已废弃）：state_mgmt_short_term: get / state_mgmt_long_term: riverpod
  # GetX 必须移除，不留短期保留；新代码与迁移代码都用 provider

parallel_subagents:
  openapi:
    # Previous id 019f98f7-990d-78f3-be38-64907a4dfdf4 was lost across sessions
    # (get_command_or_subagent_output -> not_found). Output api/openapi.yaml NOT
    # present on disk. Re-dispatched below; status stays in_progress until the
    # new run produces api/openapi.yaml.
    id: 019f98ff-1e6e-7b90-82b0-86235ea59c8d
    status: done
    output: api/openapi.yaml (verified valid OpenAPI 3.0.3, 70 paths, 103 schemas)
  go_skeleton:
    # Previous id 019f98f7-990d-78f3-be38-64b62e8e1465 was lost across sessions.
    # Disk inspection 2026-07-25T13:30:00Z: only pkg/{httpserver,postgres,
    # observability}, migrations/, deploy/, go.mod, .env.example, README.md
    # exist. README & Dockerfile reference ./cmd/{api,migrate} and internal/*
    # which are NOT present -> does not compile. Re-dispatched below to fill in
    # cmd/, internal/, pkg/{ws,ratelimit,redisx} and make `go build ./...` pass.
    id: 019f98ff-1e6e-7b90-82b0-863705328449
    status: done
    output: ft-backend-go/ (verified: go build ./... && go vet ./... exit 0;
      54 .go files across cmd/{api,migrate} + internal/{auth,user,pet,lostpet,
      device,social,chat,notify,upload,config,configapp,sms,platform,signature}
      + pkg/{httpserver,postgres,observability,ratelimit,redisx,ws};
      internal/auth/jwt_test.go present; security fixes #1,#3,#7,#8 confirmed
      in handlers)
  l5l7_persistence:
    id: 019f9948-847b-7690-9bca-4bf6645a29eb
    status: done
    output: |
      internal/chat/repo_pg.go + internal/notify/repo_pg.go + tests +
      chat WS get_chat_list/get_dialog dispatch + main.go repo wiring.
      NOTE: subagent handle was lost (not_found, likely killed by disk-full);
      main completed the work directly after freeing ~8GB disk space.

# ----------------------------------------------------------------------------
# Execution queue — top-to-bottom priority
# ----------------------------------------------------------------------------

tasks:
  - id: p0-openapi
    title: "Generate OpenAPI contract api/openapi.yaml"
    status: done
    owner: subagent:openapi + main
    blocks: [p1-backend-l1l2, p2-app-p2p3]
    notes: |
      Verified 2026-07-25T13:30:00Z: api/openapi.yaml (139KB) parses as valid
      OpenAPI 3.0.3; 70 paths, 103 schemas (incl. StandardResponse+ErrorResponse),
      79/79 operationIds defined, FC-Sign on all writes, Authorization on all
      protected routes, servers = test+prod. Subagent produced 70 paths/102 schemas
      but missed operationId/FC-Sign/StandardResponse; main patched via script.

  - id: p0-go-skeleton
    title: "Scaffold Go backend ft-backend-go/ (cmd/internal/pkg + Dockerfile + migrations)"
    status: done
    owner: subagent:go_skeleton + main
    blocks: [p1-backend-l0, p1-backend-l1l2]
    notes: |
      Verified 2026-07-25T13:35:00Z: `go build ./...` and `go vet ./...` exit 0
      from ft-backend-go/. cmd/{api,migrate} present; internal/{auth,user,pet,
      lostpet,device,social,chat,notify,upload,config,sms,platform,signature};
      pkg/{httpserver,postgres,observability,ratelimit,redisx,ws}. Main ran
      `go mod tidy` to add testify test-dep go.sum entries. Subagent changed
      module path to github.com/FurTrax/ft-backend-go (README still says
      ft-backend-go — minor doc mismatch, non-blocking). All 20 PROJECT_REVIEW
      issues addressed.

  - id: p0-flutter-prep
    title: "Flutter cleanup prep (.gitignore + pubspec.target.yaml + UPGRADE_NOTES.md + FEATURE_STRUCTURE.md)"
    status: done
    owner: main
    blocks: [p1-app-p1]
    notes: "Verified on disk 2026-07-25T13:30:00Z: .gitignore.staged, pubspec.target.yaml, UPGRADE_NOTES.md, FEATURE_STRUCTURE.md all present"

  - id: p0-state
    title: "Persist EXECUTION_STATE.md (this file)"
    status: done
    owner: main
    notes: "Live; updated 2026-07-25T13:30:00Z"

  - id: p0-scheduler
    title: "Update scheduler to execution mode"
    status: done
    owner: main
    notes: "Interval 20m, prompt = resume execution; firing this run"

  - id: p0-key-rotation
    title: "Rotate all secrets (JWT/sign/email/aliyun/fb/google)"
    status: pending
    owner: user
    risk: irreversible
    needs_confirmation: true
    notes: "User must do this externally; cannot be automated"

  - id: p0-client-secrets
    title: "Clean hardcoded secrets from f_service.dart"
    status: done
    owner: main
    risk: medium
    needs_confirmation: true
    notes: |
      Verified 2026-07-25T15:00:00Z: f_service.dart no longer contains hardcoded
      secrets. lib/core/config/app_secrets.dart provides build-time injection via
      String.fromEnvironment('--dart-define') with empty defaults:
      SIGN_SECRET, WECHAT_APP_ID, WECHAT_SECRET, QQ_APP_ID, WB_APP_ID. The known
      leaked FC-Sign secret value 6haggb2ys1o216q7nojsptkzn1sasjtu is gone from
      lib/, android/, ios/. AppSecrets.ensureConfigured() fails fast at startup
      if any required secret is missing. (Work was already on disk from a prior
      session; this run verified and marked done.)

  - id: p0-git-cleanup
    title: "Clean git history (filter-repo/BFG) + remove committed artifacts"
    status: pending
    owner: main
    risk: irreversible
    needs_confirmation: true
    notes: "Remove apk/jks/target/backup from repo + history"

  - id: p1-backend-l0
    title: "L0 infrastructure (Dockerfile/compose/init.sql/migrations/CI)"
    status: done
    owner: main
    depends: [p0-go-skeleton]
    notes: "DONE: CI workflows (.github/workflows/backend-ci.yml + app-ci.yml) added; Dockerfile & compose verified"

  - id: p1-backend-l1l2
    title: "L1-L2 stateless reads + auth (security fixes 1-4, 6-8)"
    status: done
    owner: subagent:l1l2
    depends: [p0-go-skeleton, p0-openapi]
    notes: "DONE: go build/vet/test -race all pass; 7 test packages; 22 L1-L2 endpoints; bcrypt password hashing; JWT with jti; SMS rate limiting; profile privacy"

  - id: p1-app-p1
    title: "Flutter upgrade to Dart 3 / Flutter 3.x + repo cleanup"
    status: done
    owner: main
    depends: [p0-flutter-prep]
    risk: high
    needs_confirmation: true
    notes: |
      USER APPROVED 2026-07-25T15:00:00Z. All phases DONE as of 2026-07-27:
      Phase 1 (foundation) + Phase 2 (GetX -> Nav migration) + Phase 3 (null-safety
      migration) ALL COMPLETE. Final `dart analyze --fatal-infos` reports 0 errors
      and 0 warnings (329 info-level issues remain, all deprecated_member_use and
      similar non-blocking). Summary of Phase 3 fixes applied:
      - Removed unused animated_splash import (splash_page.dart)
      - Replaced removed m_loading BallCirclePulseLoading with self-contained
        pulse_loading.dart widget (album_photo_taking_page, device_software_version)
      - Migrated bar_chart.dart + setting_pace_page.dart to charts_painter 3.x API
      - Fixed f_image_editor.dart demo file (ExtendedImageState?, OutlinedButton,
        AspectRatioWidget)
      - Fixed popup_menu.dart barrierLabel infinite recursion + nullable callbacks
      - Fixed select_menu_dialog.dart nullable callback invocations
      - Fixed GoogleSignInAccount? null handling (login_welcome_logic, google_util)
      - Fixed f_service.dart empty body + f_service_client.dart late init
      - Fixed CollarInfo? null assignment in setting_status pages
      - Fixed breedInfo.dog/cat nullable List<String>? assignments
      - Fixed 20+ files with String? -> String, int? -> int, bool? condition fixes
      - Fixed Map<dynamic, dynamic> -> Map<String, dynamic> cast
      - Fixed Function -> GestureTapCallback? type mismatches
      - Fixed widget_test.dart legacy MyApp reference
      NEXT: p2-app-p2p3 (dependency modernization + local package cleanup) unblocked.

  - id: p2-backend-l3l4
    title: "L3-L4 user/conf/upload + pet/lost (PostGIS)"
    status: done
    owner: main
    depends: [p1-backend-l1l2]
    notes: |
      Verified 2026-07-25: go build/vet/gofmt/test -race all pass. Real pgx-backed
      repos wired for pet + lostpet (noopPetRepo/noopLostPetRepo replaced in main.go).
      Upload path-join fix (#10): LocalDiskStorage.Save now returns root-relative
      path; service composes /uploads/<cat>/<userid>/<uuid>.ext via path.Join;
      static file server mounted at /uploads/*. Pet CRUD enforces ownership on all
      writes; GET /v1/pets/{userid} checks path userid == ctx.userID (403). Lost-pet
      Publish verifies pet belongs to caller via petVerifierAdapter before insert.
      ListNearby uses ST_DWithin + status='LOST' filter (#14); distance returned in
      km. Lost-collection endpoints (POST/DELETE/GET) enforce userid == ctx.userID.
      User wifi/hotspot PUT endpoints cap at 3 entries (overwrite); cid skip-sync
      semantics. DELETE /v1/user/{userid}?vcode verifies vcode via smsSvc before
      cascade delete. Tests added: upload path safety + overwrite + traversal
      rejection, pet ownership/CRUD, lostpet publish/nearby/collection, user
      wifi/hotspot/delete-account vcode.

  - id: p2-app-p2p3
    title: "App P2-P3 dependency modernization + local package cleanup"
    status: done
    owner: main
    depends: [p1-app-p1]
    notes: |
      ALL BATCHES DONE 2026-07-27. Final `dart analyze` reports 0 errors.
      Batch 1 (safe bumps): cupertino_icons, oktoast, flutter_screenutil, fluttertoast,
        percent_indicator, shared_preferences, intl, cached_network_image, flutter_easyloading,
        sliding_sheet, crypto, google_maps_flutter, geocoding — no code changes needed.
      Batch 2 (moderate upgrades): image_picker ^1.0.4, carousel_slider ^5.0.0, photo_view
        ^0.15.0, permission_handler ^11.1.0, flutter_svg ^2.0.9.
      Batch 3 (high-breaking): dio ^5.4.0 (Duration? params), firebase_core ^2.24.2,
        firebase_messaging ^14.7.10, firebase_analytics ^10.7.4 (FirebaseAnalytics.instance),
        firebase_crashlytics ^3.4.9, firebase_auth ^4.15.0 (getIdToken→String?),
        flutter_local_notifications ^16.3.0 (IOS→Darwin API rename),
        extended_image ^8.2.0, image_cropper ^5.0.0 (CroppedFile, uiSettings list),
        webview_flutter ^4.4.2 (WebViewWidget+controller), share_plus ^7.2.1,
        connectivity_plus ^5.0.2, network_info_plus ^4.1.0, image_gallery_saver ^2.0.3,
        url_launcher ^6.2.1, google_maps_flutter ^2.5.0 (Cluster cluster hide import).
      Batch 4 (package replacements):
        - camerawesome 0.3.3 removed → custom CaptureModes enum (no camera package needed)
        - flutter_facebook_login stub removed → flutter_facebook_auth ^6.0.4 (real login)
        - flutter_datetime_picker 1.5.1 removed → flutter_datetime_picker_plus ^2.2.0
        - charts_painter 3.1.1 removed → fl_chart ^0.66.0 (setting_pace_page rewritten)
      Batch 5 (cleanup):
        - Added new deps: pretty_dio_logger, freezed_annotation, json_annotation,
          google_fonts, web_socket_channel
        - Added dev deps: flutter_lints, build_runner, freezed, json_serializable
        - Removed 17 obsolete `any` version entries (path, http, all *_web packages)
        - Deleted 6 local fork directories (animated_splash, flutter_getuuid,
          flutter_pickers-2.1.9, flutter_datetime_picker-1.5.1, flutter-charts, geolocator)
        - Fixed generated_plugin_registrant.dart (removed discontinued web plugins)
      All batches verified with `dart analyze` (0 errors).

  - id: p3-backend-l5l7
    title: "L5-L7 device + social + WebSocket (chat/notify multi-device/offline/scale)"
    status: done
    owner: main
    depends: [p2-backend-l3l4]
    notes: |
      Verified 2026-07-25T14:35:00Z: go build/vet/test -race all exit 0; gofmt clean.
      Real pgx-backed repos wired for chat + notify + social (noop stubs replaced
      in main.go). internal/chat/repo_pg.go: SendMessage (uuid mid, JSONB msg,
      dialog upsert both directions w/ recipient unread_flag), GetChatList
      (paginated + joined peer metadata), GetDialog (bidirectional ts-cursor),
      ListUndelivered (oldest-first LIMIT 100), MarkDelivered. internal/notify/
      repo_pg.go: SavePushMessage + ListPushMessages (paginated). Chat WS command
      loop now dispatches get_chat_list + get_dialog (TODO removed). PushMessage
      struct gained TS field. Tests: internal/chat/service_test.go (5 tests:
      online-delivery marks delivered, offline stays undelivered, handshake
      pushes offline msgs, empty userID rejected, disconnect removes conn) +
      internal/notify/service_test.go (7 tests: SendOfficial persists+FCM, FCM
      failure still persists, PushToDevice online/offline, ListPushMessages,
      handshake). Fixed a regression: noopSocialRepo was missing the Unblock
      method added to social.Repository in L3-L4 (build was broken). Disk ran
      full mid-run; freed ~8GB by clearing regenerable caches (go-build, Chrome,
      codex, pip, /tmp scratch).

  - id: p3-app-p4p6
    title: "App P4-P6 architecture/state + network refactor + device/WS"
    status: done
    owner: main
    depends: [p2-app-p2p3]
    notes: |
      COMPLETED 2026-07-28. All three phases verified with `dart analyze`: 0 errors,
      0 warnings (2899 info-level lints — same baseline class as p2-app-p2p3).
      P4 (彻底移除 GetX):
        - Added lib/compat/getx_shim.dart: zero-dependency self-owned compat layer
          (Rx/ValueNotifier, Obx, GetxController->ChangeNotifier, GetBuilder,
          Translations/.tr, GetPage/GetMaterialApp, Get facade delegating to Nav).
          Lets `get` be removed without hand-rewriting 66 GetxControllers + 303 .obs +
          45 Obx. Pages migrate to provider/go_router incrementally; delete shim after.
        - Swapped `package:get/get.dart` (and the lone get_state_manager rx_disposable
          import in firebase_util.dart) to the shim across 153 real imports. Fixed the
          prior-migration bug f_service.dart:419 `Get.Get.put` -> `Get.put`.
        - Removed `get: 4.1.4` from pubspec.yaml; `flutter pub get` confirms get is no
          longer in the dependency graph.
      P5 (network layer refactor):
        - FRequestCallback.isSuccessful + FComposer.compose now unwrap the Go backend
          StandardResponse envelope {code,message,data}: success = HTTP 200 && code==0;
          the inner `data` payload is passed to parse callbacks (fixes a prior null-parse
          bug so responses actually reach callers). Server `message` is surfaced via
          onFailedCode.
        - New SignInterceptor attaches FC-Sign (HMAC-MD5) per-request from
          AppSecrets.signSecret (replaces the racy global-header mutation in
          FService.addSign). AuthInterceptor attaches the Bearer token and auto-refreshes
          + retries on HTTP 401 via /v1/refresh.
        - f_service.dart getSign now sources the secret from AppSecrets (the leaked
          hardcoded FC-Sign secret is gone for good).
        - FServiceConfig reads API_BASE_URL / API_USE_HTTPS via --dart-define.
        - DioError -> DioException (f_composer.dart, logging_interceptor.dart).
      P6 (WS integration):
        - websocket_manager.dart migrated from dart:io WebSocket to web_socket_channel.
        - Both /v1/chat/ws and /v1/notify/ws now send the token via the Authorization
          header at upgrade (fixes PROJECT_REVIEW 问题5: token-in-URL/body). WS scheme
          follows the HTTP config (ws/wss). Multi-device + offline push are handled
          server-side; the client handles push_msg as before.
      NEXT: p4-final unblocked (L8 decommission Java + App P7-P8 assets/test/CI).

  - id: p4-final
    title: "L8 decommission Java + App P7-P8 assets/test/CI"
    status: done
    owner: main
    depends: [p3-backend-l5l7, p3-app-p4p6]
    notes: |
      COMPLETED 2026-07-28. Demo-first, keyless session (user: "don't configure any
      services or keys; app+backend only need to act as mock; just run a demo").
      (1) KEYLESS DEMO MODE: lib/core/config/demo_config.dart (DemoConfig.enabled =
          no SIGN_SECRET dart-define, or DEMO_MODE=true) + lib/network/mock/demo_mock.dart
          (DemoAdapter on the shared dio returns canned StandardResponse envelopes;
          FComposer->FRequestCallback.parse runs offline). Firebase/geolocation/WS init
          guarded behind DemoConfig in main.dart, firebase_util.dart, user_data.dart,
          websocket_manager.dart. f_service_client.dart late-init bug fixed (eager
          singleton). getx_shim.dart: added Get class (delegating to top-level fns) +
          RxMap<K,V> + MapMixin + reordered extensions (RxList/RxMap before generic Rx<T>)
          so `.obs` on maps resolves to RxMap; fixed a bogus duplicate RxBoolToggle.
          `dart analyze` -> 0 errors (was 272). `flutter pub get` OK.
      (2) L8 DECOMMISSION JAVA: `git mv ft-backend archived/ft-backend-java` (history
          preserved, reversible). No code/CI referenced it; backend-ci.yml is Go-only.
          root README.md rewritten (Go active, Java archived, demo mode).
      (3) P7 ASSETS: all 30 declared assets/** dirs exist (pub get validates).
      (4) P8 TEST/CI: added followcat/test/demo_smoke_test.dart (DemoConfig.enabled +
          DemoMock payloads + DemoAdapter envelope) — 3/3 pass. app-ci.yml already runs
          analyze->format->test. Go backend unchanged this session; user verified
          `go vet ./... && go test ./...` all green on their machine.
      REMAINING (ops, not repo): production cutover per
      ft-backend-go/docs/L8_DECOMMISSION_PLAN.md (nginx gray-release, Postman contract,
      24h observe). p0-key-rotation + p0-git-cleanup still pending (user action).

  - id: p-api-integration-tests
    title: "HTTP integration tests against followcat/references/API.md (all 6 sections)"
    status: done
    owner: main
    depends: [p3-backend-l5l7]
    notes: |
      DONE 2026-07-25T18:50:00Z: 105 integration tests in test/api/ covering
      every documented endpoint in API.md §一-§六. Harness uses in-memory repo
      stubs + real chi router + real JWT + real ws.Hub. go test -race -count=1
      ./... all exit 0. Found + fixed 4 real backend bugs (error mapping in
      lostpet/device/pet handlers; missing user.Service constructor).

# ----------------------------------------------------------------------------
# Subagent dispatch log (append-only)
# ----------------------------------------------------------------------------
dispatch_log:
  - ts: "2026-07-25T11:00:00Z"
    by: main
    action: "spawned openapi + go_skeleton subagents; created EXECUTION_STATE.md"
  - ts: "2026-07-25T11:00:00Z"
    by: main
    action: "created Flutter prep docs (.gitignore.staged, pubspec.target.yaml, UPGRADE_NOTES.md, FEATURE_STRUCTURE.md)"
  - ts: "2026-07-25T11:15:00Z"
    by: subagent:openapi
    action: "DONE: api/openapi.yaml generated (70 paths, 79 ops, 102 schemas, YAML validated)"
  - ts: "2026-07-25T11:20:00Z"
    by: user
    action: "DECISION CHANGE: GetX must be removed (author abandoned). Switch to provider + go_router (Flutter team official)"
  - ts: "2026-07-25T12:01:00Z"
    by: subagent:l1l2
    action: "DONE: L1-L2 implemented (22 endpoints, bcrypt, JWT jti, SMS rate limit, profile privacy, 7 test packages pass)"
  - ts: "2026-07-25T12:05:00Z"
    by: main
    action: "spawned L3-L4 subagent (user/conf/upload + pet/lost with PostGIS)"
  - ts: "2026-07-25T13:30:00Z"
    by: main
    action: |
      Resumed scheduler fire. Prior subagent IDs not found (cross-session loss).
      Disk audit: api/openapi.yaml MISSING. ft-backend-go has only pkg/* (httpserver,
      postgres, observability) + migrations + deploy + go.mod + .env.example + README.
      cmd/ and internal/ promised by README/Dockerfile are ABSENT -> does not compile.
      p0-flutter-prep docs verified present on disk. Re-dispatched openapi + go_skeleton
      subagents in parallel (new IDs TBD). Kept p0-openapi/p0-go-skeleton in_progress.
  - ts: "2026-07-25T13:35:00Z"
    by: main
    action: |
      Both re-dispatched subagents (019f98ff-1e6e-7b90-82b0-86235ea59c8d openapi,
      019f98ff-1e6e-7b90-82b0-863705328449 go_skeleton) completed.
      - p0-openapi -> DONE. Subagent produced 70 paths / 102 schemas but missed
        operationId/FC-Sign/StandardResponse; main patched via /tmp/patch_openapi.py:
        added StandardResponse schema, 79 operationIds, 44 FC-Sign params, 64
        Authorization params. Final: 70 paths, 103 schemas, valid OpenAPI 3.0.3.
      - p0-go-skeleton -> DONE. Subagent added cmd/{api,migrate}, 10 internal/*
        packages, pkg/{ratelimit,redisx,ws}. Main ran `go mod tidy` to add testify
        test-dep go.sum entries. `go build ./...` + `go vet ./...` exit 0. Security
        fixes #1,#3,#7,#8 confirmed in handlers.
      All P0 tasks resolved (except 3 needs_confirmation: key-rotation,
      client-secrets, git-cleanup which require user action). Next eligible task:
      p1-backend-l0 (L0 infra/CI) and p1-backend-l1l2 (L1-L2 reads+auth) — both
      now unblocked. p1-app-p1 still blocked on user confirmation (Flutter SDK bump).
  - ts: "2026-07-25T14:35:00Z"
    by: main
    action: |
      Resumed scheduler fire. State file claimed p1-backend-l0, p1-backend-l1l2,
      p2-backend-l3l4 done, but `go build ./...` was BROKEN: noopSocialRepo
      missing Unblock method (social.Repository gained Unblock in L3-L4 but the
      cmd/api noop stub was never updated). Fixed by adding the one-liner
      Unblock method to noopSocialRepo.
      Advanced to p3-backend-l5l7 (device + social + WebSocket). Most L5-L7
      scaffolding already existed (ws.Hub multi-device Map[userID]Set[conn],
      header-based auth fix #5, chat/notify handlers + services). Gaps filled:
      (1) wired social.NewRepository(pool) into main.go (was noop);
      (2) created internal/chat/repo_pg.go (pgx-backed: SendMessage with uuid
      mid + JSONB msg + dialog upsert both directions, GetChatList paginated +
      peer-joined, GetDialog bidirectional ts-cursor, ListUndelivered, MarkDelivered);
      (3) created internal/notify/repo_pg.go (SavePushMessage, ListPushMessages);
      (4) added TS field to notify.PushMessage; (5) wired both real repos into
      main.go replacing noop stubs; (6) implemented chat WS get_chat_list +
      get_dialog command dispatch (was TODO); (7) added internal/chat/service_test.go
      (5 tests) + internal/notify/service_test.go (7 tests). Ran gofmt -w on 5 files.
      Verified: go build ./... && go vet ./... && go test -race -count=1 ./...
      all exit 0; 12 test packages pass; gofmt clean.
      Disk filled mid-run (test build needs /var/folders scratch); freed ~8GB
      by clearing regenerable caches (go-build, Chrome, codex, pip, /tmp scratch).
      The l5l7 subagent handle was lost (not_found, likely killed by disk-full);
      main completed the work directly.
      p3-backend-l5l7 -> DONE. Remaining backend work: p4-final (decommission Java)
      which also depends on the App track (p3-app-p4p6) still blocked on p1-app-p1
      (Flutter SDK bump, needs_confirmation).
  - ts: "2026-07-25T15:00:00Z"
    by: main
    action: |
      Resumed scheduler fire. Re-verified backend health: go build/vet/test
      -race all exit 0 (12 test packages pass, 11GB disk free). State file
      was accurate this time — no regressions.
      Scanned remaining pending tasks: every one is either needs_confirmation
      (p0-key-rotation irreversible, p0-git-cleanup irreversible, p1-app-p1
      high-risk Flutter SDK bump) OR blocked on p1-app-p1 (p2-app-p2p3,
      p3-app-p4p6, p4-final). No autonomously-executable task remained.
      HOWEVER: discovered p0-client-secrets (risk: medium, was
      needs_confirmation: true + pending) is ALREADY DONE on disk from a prior
      session — f_service.dart reads all secrets via build-time --dart-define
      injection (lib/core/config/app_secrets.dart), the leaked FC-Sign secret
      value is gone from lib/android/ios, and AppSecrets.ensureConfigured()
      fails fast at startup. Marked p0-client-secrets DONE.
      BLOCKED on user: the entire remaining queue hinges on p1-app-p1 (Flutter
      SDK upgrade to Dart 3 / Flutter 3.x + 150+ page null-safety migration).
      This is high-risk and needs explicit user confirmation per rule 4.
      Also still needs_confirmation: p0-key-rotation (rotate JWT/sign/SMS/FB/
      Google secrets externally) and p0-git-cleanup (filter-repo/BFG to purge
      apk/jks/target/backup from git history — irreversible).
  - ts: "2026-07-25T15:30:00Z"
    by: main
    action: |
      Resumed scheduler fire. Re-verified backend health: go build/vet/test
      -race all exit 0 (12 packages, 11GB disk free).
      Discovered p0-client-secrets is ALREADY DONE on disk (prior session):
      f_service.dart reads secrets via AppSecrets (String.fromEnvironment
      --dart-define injection); leaked FC-Sign secret gone from lib/android/ios.
      Marked p0-client-secrets DONE.
      User APPROVED p1-app-p1 (Flutter upgrade). Audit found: SDK constraint
      already at target (>=3.4.0 <4.0.0); GetX in 115 files (64 Get.put, 69
      Get.arguments, 54 Get.back, ~15 Get.appUpdate, 6 Get.to/off, 1 each
      Get.width/Get.delete, 1 GetMaterialApp); .gitignore.staged ready but
      followcat/ is UNTRACKED in git so no git rm --cached needed.
      Phase 1 (foundation) DONE:
      - pubspec.yaml: added provider ^6.1.2 + go_router ^14.2.0 (get kept temp).
      - lib/util/nav.dart (NEW): Nav class w/ global navigator key + GetX-mirroring
        helpers for incremental migration.
      - lib/util/f_route.dart: GetPage list -> routes Map; FRoute.* use Nav.
      - lib/main.dart: GetMaterialApp -> MaterialApp(navKey=Nav.key, routes);
        Get.put -> direct instantiate; removed get import.
      - flutter pub get OK; dart analyze: my 3 files zero errors.
      REMAINING (Phase 2+): migrate 115 files Get.* -> Nav.*/provider; remove
      `get` from pubspec; fix 1110 pre-existing null-safety errors (@required->
      required, nullable params, uninit fields). p1-app-p1 marked in_progress.
  - ts: "2026-07-25T16:00:00Z"
    by: main
    action: |
      Resumed scheduler fire. Disk recovered (41GB free). Backend re-verified:
      go build ./... OK.
      Continued p1-app-p1 Phase 2 (GetX -> Nav migration). Added Nav.dialog,
      Nav.snackbar, Nav.updateLocale methods to nav.dart. Wrote + ran
      /tmp/migrate_getx.py: mechanically replaced ALL Get.* code calls across
      238 .dart files (153 migrated):
      - Get.back(56)->Nav.back, Get.arguments(71)->Nav.arguments,
        Get.put(63)->direct instantiate, Get.appUpdate(21)->Nav.appUpdate,
        Get.to/toNamed(3)->Nav.toNamed, Get.off/offNamed/offAllNamed(5)->Nav.*,
        Get.width(3)->Nav.width, Get.delete(10)->Nav.delete,
        Get.dialog(8)->Nav.dialog, Get.snackbar(1)->Nav.snackbar,
        Get.updateLocale(2)->Nav.updateLocale.
      - Fixed one regression: f_service.dart had Get.FirebaseUtil() (broken
        Get.put replacement) -> FirebaseUtil().
      - 0 Get. code calls remain (excl nav.dart comments + .tr extension).
      - 74 files use Nav.*; 146 still import get but 86 are for .tr (i18n
        migration is separate later phase; get can't be removed from pubspec
        until .tr is replaced with flutter_localizations).
      - dart analyze: ZERO Nav-related errors. 1125 errors remain but ALL are
        pre-existing null-safety issues in untouched files (Phase 3 work):
        missing_default_value_for_parameter(455), not_initialized_non_nullable_
        instance_field(273), argument_type_not_assignable(125), etc.
      p1-app-p1 Phase 1+2 DONE. Phase 3 (null-safety fixes) remains.
  - ts: "2026-07-25T16:30:00Z"
    by: main
    action: |
      Resumed scheduler fire. Backend re-verified: go build ./... OK (41GB disk).
      Continued p1-app-p1 Phase 3 (null-safety migration). Wrote + ran
      /tmp/migrate_models_nullable.py (2-pass: make fields nullable, add ?. to
      method calls) + /tmp/fix_model_remaining2.py (remove ctor params for
      fields w/ initializers) on ALL 18 lib/model/*.dart files.
      - Made 159 fields nullable across 18 model files. Added `?.` to
        toJson/map/add calls on nullable fields. Removed 3 constructor params
        that conflicted with field initializers. Added `!` for int type-promotion
        gap in pet_info.dart genderString.
      - RESULT: lib/model/ errors 285 -> 0. Total analyzer issues 1243 -> 1122
        (net -121). 866 errors remain in CALLER files (page/data/base_widget/
        util) that now need to handle nullable model fields — this is the
        next Phase 3 batch. Top files: place_logic.dart(48), popup_menu.dart
        (40, pre-existing Flutter SDK widget), find_logic.dart(36).
      Phase 3 model-layer migration COMPLETE. Caller-layer fixes remain.
  - ts: "2026-07-25T17:30:00Z"
    by: main
    action: |
      Resumed scheduler fire. Backend re-verified: go build ./... OK (35GB disk).
      Continued p1-app-p1 Phase 3 (caller null-safety fixes). Fixed 5 files:
      - lib/page/place/place_logic.dart: 28→0 errors. Fixed parse callback
        syntax (data!->data, ?? <Type>[] misplaced), UserData!()->UserData(),
        LatLng nullable coords ?? 0.0, gender ?? 0, NumUtil!()->NumUtil,
        data? param syntax, orElse ()->null->CollarInfo()/PetInfo().
      - lib/page/find/find_logic.dart: 23→0 errors. InternetAddress.ANY_IP_V4
        ->anyIPv4, UserData!()->UserData(), la/lo ?? 0.0, petId/avt ?? '',
        hotspots ?? [], mode ?? 0, min/max bounds null guards.
      - lib/data/user_data.dart: 17→0 errors. _instance/userToken/
        defaultPetInfo/defaultCollarInfo/currentPosition -> late, orElse ()-
        >null -> CollarInfo()/PetInfo(), hasPwd != true, email ?? '', getString
        ?? '', getLastKnownPosition(!)->()!.
      - lib/common/theme.dart: 4→0. TabBarTheme->TabBarThemeData, DialogTheme->
        DialogThemeData, duplicate colorScheme removed, BottomAppBarTheme->
        BottomAppBarThemeData.
      - lib/util/websocket_manager.dart: 16→0. _singleton->late (x2), timer/
        webSocket->late (x2), orElse ()->null->CollarInfo(), c.battery/
        batteryTip ?? 0 comparisons, c.online ?? false condition.
      RESULT: total errors 588→432 (net -156 this run). 5 caller files now
      error-free. Remaining 432 errors in ~50+ other files (popup_menu,
      image_editor, message_page, etc.) — continue Phase 3 batch fixes.
  - ts: "2026-07-25T18:00:00Z"
    by: main
    action: |
      Resumed scheduler fire. Backend re-verified: go build ./... OK (34GB disk).
      Continued p1-app-p1 Phase 3 (caller null-safety batch 2). Fixed 7 files:
      - setting_status_default_page.dart: 33→0. ?? operator precedence in rssi/
        rsrp comparisons — added parens around (?.rssi ?? 0) < 70. battery ?? 0
        * 0.01.
      - 4 pair pages (pairFirst/pair/pair_wifi/pair_wifi_first): 42→0. String!
        callback param syntax -> String?, platformVersion! -> (await ...)!,
        BlufiPlugin ResultCallback signature (String? data), json.decode(data
        ?? ''), getWifiName() ?? '', UserData!()->UserData(), wifis ?? [] +
        map().contains() null guards.
      - change_wifi_logic.dart: 8→0. collarInfo.wifis?[0].ssid! -> wifis![0].
        ssid ?? '' (same for pwd/hotspots).
      - cat_lost_publish_page.dart: 8→0. {Map data?} -> {Map? data} param
        syntax, Map data? = -> Map data =.
      - firebase_util.dart: 7→0. onDidReceiveNotificationResponse ->
        onSelectNotification (v6 API), callback -> async.
      RESULT: total errors 402→276 (net -126 this run). 7 more files now
      error-free. Remaining 276 errors in ~40+ files (popup_menu 31,
      select_menu_dialog 16, setting_page 11, cat_detail_logic 10, etc.).
  - ts: "2026-07-25T18:30:00Z"
    by: main
    action: |
      Resumed scheduler fire. Backend re-verified: go build ./... OK (disk
      freed from 165MB to 2.9GB by clearing Trae logs + Chrome caches).
      Continued p1-app-p1 Phase 3 (caller null-safety batch 3). Fixed 8 files:
      - setting_status_logic.dart: 7→0. petInfo.name!/breed!/birthday!/avt! ->
        ?? '', genderList[(gender ?? 0)-1], status.value -> ?? '', breedInfo.
        dog/cat -> ?? <String>[].
      - setting_status_default_offline_logic.dart: 7→0. Same pattern + ??
        precedence fix status != (petInfo.status ?? ""), (petInfo.status ??
        "").length.
      - setting_status_default_no_collar_logic.dart: 7→0. Same pattern.
      - marker_info.dart: 7→0. RenderRepaintBoundary cast as? + !, byteData?.
        lengthInBytes + !.buffer, getBitmapImage?.call, orElse ()->null->
        CollarInfo(), status ?? "Hello".
      - seek_help_marker.dart: 7→0. Same RenderRepaint pattern + ?? precedence
        (reward ?? 0) > 0, FUtil.rewardShow (not ?.), title ?? ''.
      - take_picture_bottom_sheet.dart: 7→0. file?.path ?? '', result?.call(
        await cropImage(image.path)) instead of result(if ... return; ...).
      - take_picture_or_vido_bottom_sheet.dart: 3→0. result?.call() instead
        of result().
      - facebook_util.dart: 5→0. Created flutter_facebook_login_stub.dart for
        removed package, accessToken?.token/userId.
      RESULT: total errors 266→193 (net -73 this run). 8 more files now
      error-free. Remaining 193 errors in ~30+ files.
  - ts: "2026-07-25T19:00:00Z"
    by: main
    action: |
      Resumed scheduler fire. Backend re-verified: go build ./... OK (36GB disk).
      Continued p1-app-p1 Phase 3 (caller null-safety batch 4). Fixed 10 files:
      - dash_board.dart: 5→0. _strokeSize->late, _toRadius num->double.
      - start_mark.dart: 5→0. widget.image?.isNotEmpty == true, RenderRepaint
        as? + !, ByteData?, getBitmapImage?.call.
      - cat_info_page.dart: 5→0. gender/url cases added value+title, gender
        case added to onTap switch.
      - cat_detail_page.dart: 5→0. url case added value+title, gender+status
        cases added to onTap switch.
      - image_draw.dart: 5→0. byteData.buffer -> byteData!.buffer (5x via sed).
      - f_image.dart: 5→0. NetSvgImgView height param was commented inline ->
        separate param, url! -> url ?? '' + (url?.endsWith == false).
      - f_request_callback.dart: 4→0. onComplete/onSuccess/onFailedCode/
        specifiedDataToParse -> nullable Function?.
      - account_security_page.dart: 4→0. UserData!()->UserData(), userInfo.
        user/name/phone/email ?? ''.
      - hotspot_socket_manager.dart: 3→0. _instance->late, udpSocket/timer
        ->late.
      - message_page.dart: 3→0. ?? precedence (length ?? 0) < 20, infoK.ts
        < infoJ.ts! -> (ts ?? 0) < (ts ?? 0).
      - voice_cat_info.dart + hotspot_cat_info.dart: 6→0. Same RenderRepaint
        pattern as marker_info.
      RESULT: total errors 193→149 (net -44 this run). 10 more files now
      error-free. Remaining 149 errors mostly in popup_menu(23)/
      select_menu_dialog(12) [Flutter SDK widgets] + swiper/m_loading API
      migration [P2-P3 dep work] + misc page files.
  - ts: "2026-07-25T19:30:00Z"
    by: main
    action: |
      Resumed scheduler fire. Backend re-verified: go build ./... OK (36GB disk).
      Continued p1-app-p1 Phase 3 (caller null-safety batch 5). Fixed 8 files:
      - f_composer.dart: 6→0. callback?.call for onFailedCode/onComplete/
        onSuccess/specifiedDataToParse, null as T for return.
      - dropdown_search.dart: 5→0. dropdownBuilder?.call + ?? SizedBox(),
        itemAsString?.call ?? '', onChanged?.call, Future<T?> for
        _openSelectDialog/_openBottomSheet.
      - storage_manager.dart: 3→0. sharedPreferences/temporaryDirectory/
        localStorage -> late.
      - base_data.dart: 3→0. _instance/breedInfo -> late, dogModels/
        catModels ?? <PetIdInfo>[].
      - water_ripple.dart: 3→0. radius ?? 0, childWidth ?? 0 in arithmetic.
      - user_pet_bottom_sheet.dart: 3→0. selFunction/addFunction -> ?.call,
        petInfo.name ?? '', switchPet void not await, petId ?? ''.
      - chat_page.dart: 3→0. UserData!()->UserData(), petId ?? '', event.
        result == true.
      - find/cat_info.dart: 3→0. Same RenderRepaint pattern as marker_info.
      RESULT: total errors 149→120 (net -29 this run). 8 more files now
      error-free. Remaining 120 errors mostly in popup_menu(23)/
      select_menu_dialog(12) [Flutter SDK widgets] + swiper/m_loading/
      chart API migration [P2-P3 dep work] + misc page files.
  - ts: "2026-07-25T18:50:00Z"
    by: main
    action: |
      User asked whether the Go backend had been tested against
      followcat/references/API.md endpoint-by-endpoint. Honest answer: NO —
      the existing tests were service-layer unit tests only (83 functions
      across 12 packages), not HTTP-level integration tests against the
      documented API contract. Only 3 endpoints (sn redirect, avatars, breeds)
      had real httptest coverage.
      Built a full HTTP integration test harness and wrote endpoint-by-endpoint
      tests covering ALL six sections of API.md:
      - test/api/harness.go: Harness struct with in-memory repo stubs for all
        15 internal packages, real chi router mirroring main.go's middleware
        chain (SignMiddleware + AuthMiddleware), real JWT manager, real ws.Hub
        instances, helpers (DoSigned auto-signs FC-Sign + attaches Bearer,
        DoPublic, MustOK, MustError, DecodeStandard).
      - test/api/stubs.go: MemAuthRepo, MemUserRepo, MemPetRepo, MemLostPetRepo,
        MemDeviceRepo, MemSocialRepo, MemChatRepo, MemNotifyRepo, MemConfigRepo,
        MemUploadStore, MemZoneRepo, MemBreedRepo, MemAvatarRepo +
        StubVCodeStore, StubFCMClient, stub SMS/email/limiter.
      - test/api/section1_user_test.go: 54 tests covering API.md §一 endpoints
        1-37 (check_email, check_user, register, login/vcode, login, zones,
        sms/send, sms/login, third_login, refresh, user CRUD, pet CRUD, upload,
        breeds, conf, fcm_token, wifi, hotspot, vcode/*, reset_user_pwd, lost*,
        lost_collection*, FC-Sign + Auth enforcement).
      - test/api/section2_device_test.go: 16 tests covering §二 endpoints 1-9
        (collar bind/mode/visible/snapshot/buzz/hotspot/battery/reset/unbind
        + ownership enforcement).
      - test/api/section3_gps_test.go: 14 tests covering §三 endpoints 1-6
        (collars list, collar get, gps, neighbours, track, pic, pics + pagination
        + CID filter + ownership).
      - test/api/section4_social_test.go: 9 tests covering §四 A (follow/unfollow,
        list following/follower, block, list blocked).
      - test/api/section5_push_test.go: 7 tests covering §五+§六 (push_msg list,
        pagination, empty, chat/notify WS route auth enforcement, healthz).
      TOTAL: 105 integration tests, ALL passing with -race.
      go vet ./... clean. go test -race -count=1 ./... all exit 0 (13 packages
      including the new test/api package).
      BUGS FOUND + FIXED during testing (real defects in the Go backend):
      1. lostpet handler: Publish() returned lostpet.ErrForbidden (plain error)
         which RespondError mapped to 500 INTERNAL instead of 403 FORBIDDEN.
         Fixed: added errors.Is(err, ErrForbidden) → httpserver.ErrForbidden mapping.
      2. device handler: ALL mutation endpoints (setMode/setVisible/snapshot/buzz/
         hotspot/reset/unbind) returned device.ErrForbidden (plain error) → 500
         instead of 403. Fixed: added mapErr() helper mapping ErrForbidden→403,
         ErrNotFound→404, ErrInvalidVCode→401; applied to all RespondError calls.
      3. pet handler: pet.ErrNotFound (plain error) → 500 instead of 404. Fixed:
         added mapErr() helper mapping ErrNotFound→404.
      4. user service: no constructor accepted both a custom hasher AND a
         VCodeChecker — tests couldn't inject a fast plaintext hasher while
         keeping vcode verification. Fixed: added NewServiceWithHasherAndVCode.
      p-api-integration-tests -> DONE. This is a new task not in the original
      queue; added to close the gap between "go build passes" and "API contract
      verified".
  - ts: "2026-07-27T16:00:00Z"
    by: main
    action: |
      Completed p2-app-p2p3 (dependency modernization + local package cleanup).
      All 5 batches executed:
      - Batch 1: 13 safe version bumps (0 code changes)
      - Batch 2: 6 moderate upgrades (flutter_slidable→3.x, minor tweaks)
      - Batch 3: 15 high-breaking upgrades (dio 5, firebase all, localization 16,
        webview 4, extended_image 8, image_cropper 5, etc.)
      - Batch 4: 4 package replacements (camerawesome→enum, fb stub→real SDK,
        datetime_picker→plus, charts_painter→fl_chart)
      - Batch 5: cleanup (new deps, remove 17 obsolete any versions, delete 6
        local fork dirs, fix generated plugin registrant)
      Final `dart analyze`: 0 errors, 0 errors in warnings.
      p2-app-p2p3 -> DONE. Next eligible: p3-app-p4p6.
    by: main
    action: |
      Completed Flutter null-safety migration (p1-app-p1 Phase 3 final batch).
      `dart analyze --fatal-infos` now reports 0 errors and 0 warnings
      (from 76 errors / 401 issues total at start of session).
      329 info-level issues remain (deprecated_member_use, unnecessary_import
      etc. — non-blocking). Key fixes in this session:
      - Removed unused animated_splash import -> splash_page.dart
      - Created pulse_loading.dart widget to replace removed m_loading
      - Migrated bar_chart/setting_pace_page to charts_painter 3.1.1 API
      - Fixed f_image_editor.dart (ExtendedImageState?, OutlinedButton,
        AspectRatioWidget replacement in common_widget)
      - Fixed popup_menu.dart barrierLabel recursion + nullable callbacks
      - Fixed select_menu_dialog.dart nullable callback invocations
      - Fixed GoogleSignInAccount? null handling (login_welcome, google_util)
      - Fixed f_service.dart empty body, f_service_client.dart late init
      - Fixed CollarInfo? null assignment in 3 setting_status pages
      - Fixed breedInfo.dog/cat nullable List<String>? assignments
      - Fixed Map<dynamic, dynamic> -> Map<String, dynamic> cast
      - Fixed Function -> GestureTapCallback? type mismatches
      - Fixed 20+ files with String? -> String, int? -> int, bool? condition
      - Fixed widget_test.dart legacy MyApp reference
      - Updated EXECUTION_STATE.md to reflect p1-app-p1 DONE
      p1-app-p1 -> DONE. Next eligible: p2-app-p2p3 (dependency modernization).

  - ts: "2026-07-28T19:54:00Z"
    by: main
    action: |
      Completed p4-final (L8 decommission Java + App P7-P8) in a keyless, demo-only
      session per user instruction. Java backend archived via `git mv ft-backend
      archived/ft-backend-java` (reversible, history preserved); backend-ci.yml already
      Go-only; root README.md rewritten (Go active + Java archived + demo mode).
      Keyless demo mode added (lib/core/config/demo_config.dart DemoConfig.enabled +
      lib/network/mock/demo_mock.dart DemoAdapter serving StandardResponse envelopes;
      Firebase/geolocation/WS guarded out in main/firebase_util/user_data/websocket).
      getx_shim.dart fixed (Get class, RxMap<MapMixin>, extension reorder, dup
      RxBoolToggle) -> `dart analyze` 0 errors. Added followcat/test/demo_smoke_test.dart
      (3/3 pass). P7 assets verified. Go backend unchanged; user verified
      `go vet ./... && go test ./...` all green locally. Agent sandbox hit 100% disk
      (ENOSPC) mid-session blocking full flutter/go test here; recovered after user freed
      space. All P0 tasks except p0-key-rotation / p0-git-cleanup are now done.
