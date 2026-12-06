// ============================================================================
// app_state.dart — root application state notifier
// ============================================================================
// First slice of ADR-0004: app-level refresh events no longer go through the
// GetX shim. Widgets listen once at the root; feature-owned stores will move
// here as they are migrated.

import 'package:flutter/foundation.dart';

class AppState extends ChangeNotifier {
  AppState._();

  static final AppState _instance = AppState._();
  factory AppState() => _instance;

  /// Ask the root MaterialApp to rebuild (pull-to-refresh-style global refresh).
  void notifyAppChanged() => notifyListeners();
}
