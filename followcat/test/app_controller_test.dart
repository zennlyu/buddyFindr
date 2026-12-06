import 'package:flutter_test/flutter_test.dart';
import 'package:followcat/data/app_controller.dart';

class _Controller extends AppController {
  int inits = 0;
  int closes = 0;
  int notifications = 0;

  @override
  void onInit() => inits++;

  @override
  void onClose() => closes++;
}

void main() {
  test('start/close run once and update notifies listeners', () {
    final c = _Controller();
    c.addListener(() => c.notifications++);

    c.start();
    c.start();
    expect(c.inits, 1);

    c.update();
    expect(c.notifications, 1);

    c.close();
    c.close();
    expect(c.closes, 1);
  });
}
