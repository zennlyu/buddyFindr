// ============================================================================
// app_controller.dart — minimal controller lifecycle for page-owned state
// ============================================================================
// Replaces GetxController for controllers that only need start/close and
// ChangeNotifier rebuilds. Rx fields are migrated to ValueNotifier separately.

import 'package:flutter/foundation.dart';

abstract class AppController extends ChangeNotifier {
  bool _started = false;
  bool _closed = false;

  /// Run [onInit] once.
  void start() {
    if (_started || _closed) return;
    _started = true;
    onInit();
  }

  /// Run [onClose] once and dispose the notifier.
  void close() {
    if (_closed) return;
    _closed = true;
    onClose();
    dispose();
  }

  void onInit() {}
  void onClose() {}

  /// Rebuild listeners (replaces GetxController.update).
  void update() {
    if (!_closed) notifyListeners();
  }
}
