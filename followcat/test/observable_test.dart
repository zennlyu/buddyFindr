import 'package:flutter_test/flutter_test.dart';
import 'package:followcat/data/observable.dart';

void main() {
  test('Observable notifies on value change', () {
    final o = Observable<int>(1);
    var n = 0;
    o.addListener(() => n++);
    o.value = 2;
    expect(o.value, 2);
    expect(n, 1);
  });

  test('ObservableList notifies on add/set/clear', () {
    final list = ObservableList<int>(<int>[1]);
    var n = 0;
    list.addListener(() => n++);
    list.add(2);
    list[0] = 9;
    list.clear();
    expect(n, 3);
    expect(list, isEmpty);
  });

  test('ObservableMap notifies on write/remove/clear', () {
    final map = ObservableMap<String, int>(<String, int>{'a': 1});
    var n = 0;
    map.addListener(() => n++);
    map['b'] = 2;
    map.remove('a');
    map.clear();
    expect(n, 3);
    expect(map, isEmpty);
  });
}
