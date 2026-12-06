import 'package:flutter_test/flutter_test.dart';
import 'package:followcat/data/app_state.dart';

void main() {
  test('notifyAppChanged notifies root listeners', () {
    var count = 0;
    void listener() => count++;
    AppState().addListener(listener);
    addTearDown(() => AppState().removeListener(listener));

    AppState().notifyAppChanged();
    expect(count, 1);
  });
}
