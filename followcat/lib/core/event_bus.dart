// ============================================================================
// event_bus.dart — the app-wide event bus
// ============================================================================
// It lives in its own file so that features can publish/subscribe without
// importing main.dart (which used to create a 37-file import cycle back into
// the entry point).
// ============================================================================

import 'package:event_bus/event_bus.dart';

/// Process-wide event bus for cross-feature notifications.
final EventBus eventBus = EventBus();
