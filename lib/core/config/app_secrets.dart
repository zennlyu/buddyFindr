// ============================================================================
// AppSecrets — build-time injected secrets (no hardcoded values)
// ============================================================================
import 'package:followcat/core/config/demo_config.dart';

// ============================================================================
// IMPORTANT: This file replaces the hardcoded secrets that were in f_service.dart.
//
// Secrets are injected at build time via --dart-define flags:
//   flutter run \
//     --dart-define=SIGN_SECRET=... \
//     --dart-define=WECHAT_APP_ID=... \
//     --dart-define=WECHAT_SECRET=... \
//     --dart-define=QQ_APP_ID=... \
//     --dart-define=WB_APP_ID=...
//
// For CI/release builds, use --dart-define-from-file=secrets.json
//
// SECURITY NOTE (PROJECT_REVIEW.md 问题4):
//   The FC-Sign signing secret should NOT live in the client at all.
//   The correct long-term fix is to move signing to a backend gateway.
//   This file is a transitional measure — it at least keeps secrets out of
//   source code. The signing secret value below is EMPTY and must be provided
//   via --dart-define at build time.
// ============================================================================

class AppSecrets {
  AppSecrets._();

  /// FC-Sign HMAC-MD5 signing secret.
  /// ⚠️ Transitional: ideally signing moves to backend gateway.
  /// Provide via: --dart-define=SIGN_SECRET=...
  static const String signSecret = String.fromEnvironment(
    'SIGN_SECRET',
    defaultValue: '',
  );

  /// WeChat AppId. Provide via: --dart-define=WECHAT_APP_ID=...
  static const String wechatAppId = String.fromEnvironment(
    'WECHAT_APP_ID',
    defaultValue: '',
  );

  /// WeChat Secret. Provide via: --dart-define=WECHAT_SECRET=...
  static const String wechatSecret = String.fromEnvironment(
    'WECHAT_SECRET',
    defaultValue: '',
  );

  /// QQ AppId. Provide via: --dart-define=QQ_APP_ID=...
  static const String qqAppId = String.fromEnvironment(
    'QQ_APP_ID',
    defaultValue: '',
  );

  /// Weibo AppId. Provide via: --dart-define=WB_APP_ID=...
  static const String wbAppId = String.fromEnvironment(
    'WB_APP_ID',
    defaultValue: '',
  );

  /// Returns true if all required secrets have been provided.
  /// Call this at app startup to fail fast if secrets are missing.
  static bool get isConfigured {
    // In demo mode no secrets are required.
    if (DemoConfig.enabled) return true;
    return signSecret.isNotEmpty &&
        wechatAppId.isNotEmpty &&
        qqAppId.isNotEmpty &&
        wbAppId.isNotEmpty;
  }

  /// Throws if any required secret is missing.
  static void ensureConfigured() {
    if (!isConfigured) {
      throw StateError(
        'AppSecrets not configured. Provide secrets via --dart-define flags:\n'
        '  --dart-define=SIGN_SECRET=...\n'
        '  --dart-define=WECHAT_APP_ID=...\n'
        '  --dart-define=WECHAT_SECRET=...\n'
        '  --dart-define=QQ_APP_ID=...\n'
        '  --dart-define=WB_APP_ID=...\n'
        'Or use --dart-define-from-file=secrets.json',
      );
    }
  }
}
