// ============================================================================
// DemoConfig — self-contained demo mode
// ============================================================================
// When enabled, the app runs WITHOUT any backend, keys, or Firebase:
//   - FService network calls are intercepted by [DemoAdapter] and answered
//     with canned StandardResponse envelopes (see network/mock/demo_mock.dart).
//   - Firebase / Crashlytics / Analytics init is skipped.
//   - Geolocation permission + WebSocket connect are no-ops.
//
// Enable rules:
//   * Explicit:  --dart-define=DEMO_MODE=true
//   * Implicit:  no --dart-define=SIGN_SECRET provided  -> demo on
//   * Real mode: --dart-define=SIGN_SECRET=...          -> demo off (talks to
//                the backend at API_BASE_URL, defaulting to the legacy IP).
// ============================================================================

class DemoConfig {
  DemoConfig._();

  /// Explicit opt-in/out via --dart-define=DEMO_MODE.
  static const bool _explicit = bool.fromEnvironment('DEMO_MODE');

  /// True if a real FC-Sign secret was provided (i.e. real backend mode).
  static final bool _hasSignSecret =
      const String.fromEnvironment('SIGN_SECRET', defaultValue: '').isNotEmpty;

  /// Whether the app should run as a self-contained demo.
  static final bool enabled = _explicit || !_hasSignSecret;
}
