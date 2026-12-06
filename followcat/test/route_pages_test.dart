import 'package:flutter_test/flutter_test.dart';
import 'package:followcat/util/f_route.dart';

void main() {
  test('every route page constructor succeeds', () {
    for (final route in FRoute.getPages) {
      expect(route.page(), isNotNull, reason: route.name);
    }
  });
}
