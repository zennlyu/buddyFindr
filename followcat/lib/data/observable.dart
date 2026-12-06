import 'dart:collection';

import 'package:flutter/foundation.dart';

/// Minimal observable state primitives for screens that own many independent
/// values (for example the map page). They are plain [Listenable]s, so any
/// widget can rebuild with `AnimatedBuilder(animation: value)`.
///
/// This replaces the GetX `Rx`/`RxList`/`RxMap` compatibility layer.
class Observable<T> extends ValueNotifier<T> {
  Observable(super.value);
}

/// A list whose mutations notify listeners. Reads behave like a normal list.
class ObservableList<E> extends Observable<List<E>> with ListMixin<E> {
  ObservableList([List<E>? initial]) : super(initial ?? <E>[]);

  @override
  int get length => value.length;

  @override
  set length(int newLength) {
    super.value.length = newLength;
    notifyListeners();
  }

  @override
  E operator [](int index) => value[index];

  @override
  void operator []=(int index, E val) {
    super.value[index] = val;
    notifyListeners();
  }

  @override
  void add(E element) {
    super.value.add(element);
    notifyListeners();
  }

  @override
  void addAll(Iterable<E> iterable) {
    super.value.addAll(iterable);
    notifyListeners();
  }

  @override
  void clear() {
    super.value.clear();
    notifyListeners();
  }
}

/// A map whose writes/removals notify listeners. Reads behave like a normal map.
class ObservableMap<K, V> extends Observable<Map<K, V>> with MapMixin<K, V> {
  ObservableMap([Map<K, V>? initial]) : super(initial ?? <K, V>{});

  @override
  V? operator [](Object? key) => value[key as K];

  @override
  void operator []=(K key, V newValue) {
    value[key] = newValue;
    notifyListeners();
  }

  @override
  V? remove(Object? key) {
    final removed = value.remove(key);
    notifyListeners();
    return removed;
  }

  @override
  void clear() {
    value.clear();
    notifyListeners();
  }

  @override
  Iterable<K> get keys => value.keys;

  @override
  int get length => value.length;
}
