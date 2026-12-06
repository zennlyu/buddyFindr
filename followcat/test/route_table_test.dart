import 'package:flutter_test/flutter_test.dart';
import 'package:followcat/util/f_route.dart';

void main() {
  test('every FRoute entry is a unique absolute go_router path', () {
    final pages = FRoute.getPages;
    final names = pages.map((p) => p.name).toList();
    expect(names.toSet().length, names.length, reason: 'duplicate route names');
    for (final name in names) {
      expect(name.startsWith('/'), isTrue,
          reason: 'route must start with /: $name');
    }
  });
}
