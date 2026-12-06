// ============================================================================
// subscriptions.dart — lifecycle-safe event-bus subscriptions
// ============================================================================
// Controllers and widgets that listen to the app event bus must cancel their
// subscriptions when they die. Mixing in SubscriptionTracker and calling
// cancelAll() in onClose/dispose prevents the "stale listener" leaks where an
// old controller keeps reacting to events after its page is gone.
// ============================================================================

import 'dart:async';

mixin SubscriptionTracker {
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  /// Listen to [stream] and cancel automatically in [cancelAll].
  void bind<T>(Stream<T> stream, void Function(T event) onData) {
    _subscriptions.add(stream.listen(onData));
  }

  /// Cancel every subscription registered through [bind].
  void cancelAll() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
  }
}
