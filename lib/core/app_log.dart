// ============================================================================
// app_log.dart — the app's single logging entry point
// ============================================================================
// Raw print() writes to the console in release builds too (logcat / device
// logs). All diagnostic output goes through AppLog, which is debug-only.
// Never pass tokens, passwords, verification codes or full request headers.

import 'package:flutter/foundation.dart';

class AppLog {
  AppLog._();

  /// Diagnostic message (debug builds only).
  static void d(Object? message) {
    if (kDebugMode) debugPrint('$message');
  }

  /// Error message (debug builds only; production uses Crashlytics).
  static void e(Object? message) {
    if (kDebugMode) debugPrint('[error] $message');
  }
}
