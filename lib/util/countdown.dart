// ============================================================================
// countdown.dart — one 60-second resend countdown implementation
// ============================================================================
// Six auth/account screens duplicated the same Timer.periodic block (including
// a `timer = null!` that throws inside its own closure). Countdown owns the
// timer; callers only render the tick and re-enable their button on finish.

import 'dart:async';

class Countdown {
  Countdown({
    required this.seconds,
    required this.onTick,
    required this.onFinished,
  });

  final int seconds;
  final void Function(int remaining) onTick;
  final void Function() onFinished;

  Timer? _timer;
  int _remaining = 0;

  void start() {
    _timer?.cancel();
    _remaining = seconds;
    onTick(_remaining);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _remaining -= 1;
      if (_remaining <= 0) {
        timer.cancel();
        _timer = null;
        onFinished();
      } else {
        onTick(_remaining);
      }
    });
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }
}
