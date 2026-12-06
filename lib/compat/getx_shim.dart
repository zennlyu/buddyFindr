// ============================================================================
// getx_shim.dart — self-owned, zero-dependency replacement for package:get
// ============================================================================
// WHY: GetX 作者已弃坑（项目决策：移除 get 依赖）。全库 66 个 GetxController、
// 303 个 .obs、45 个 Obx、54 个 GetBuilder 手工迁移代价过高且风险大。
// 本文件用 Flutter 官方原语（ChangeNotifier / ValueNotifier / setState）
// 实现一份同形 API 的兼容层（约 400 行，无第三方依赖），使得：
//   1. `get: 4.1.4` 可以立即从 pubspec.yaml 删除；
//   2. 存量代码只需把 import 从 package:get 换成本文件，行为不变；
//   3. 新代码直接使用 provider（pubspec 已有），逐页替换本 shim 的用法；
//   4. 全部页面迁完 provider 后删除本文件。
//
// 实现映射：
//   GetxController  -> ChangeNotifier（update() = notifyListeners()）
//   GetBuilder<T>   -> StatefulWidget + AnimatedBuilder(controller)
//   Rx<T> / .obs    -> ValueNotifier<T> + Obx 构建期依赖追踪
//   Obx             -> StatefulWidget，构建时收集被读取的 Rx 并订阅
//   Get.*           -> 委托 lib/util/nav.dart（全局 navigator key）
//   Translations/.tr-> AppTranslations 静态表查询
//   GetMaterialApp  -> MaterialApp 薄包装（navigatorKey/onGenerateRoute/locale）
// ============================================================================

import 'dart:collection';

import 'package:flutter/material.dart';

import '../util/nav.dart';

// ---------------------------------------------------------------------------
// Reactive core: Rx<T>, RxList<E>, .obs extensions, Obx
// ---------------------------------------------------------------------------

/// Observer registration hook used by [Obx] during build.
typedef RxTracker = void Function(Listenable listenable);

/// Internal: the currently-building Obx registers itself here so that any
/// Rx.value read during its build subscribes it to that Rx.
RxTracker? rxProxy;

/// Reactive value holder. Reading [value] inside an [Obx] builder subscribes
/// the Obx to changes; writing [value] notifies subscribers.
class Rx<T> extends ValueNotifier<T> {
  Rx(super.value);

  @override
  T get value {
    rxProxy?.call(this);
    return super.value;
  }

  /// GetX-style call syntax: `obs()` reads the value.
  T call() => value;

  /// Force-notify listeners (GetX API compat).
  void refresh() => notifyListeners();

  @override
  String toString() => value.toString();
}

typedef RxString = Rx<String>;
typedef RxInt = Rx<int>;
typedef RxDouble = Rx<double>;
typedef RxBool = Rx<bool>;

/// Reactive list. Mutating methods notify listeners; reads inside Obx track.
class RxList<E> extends Rx<List<E>> with ListMixin<E> {
  RxList([List<E>? initial]) : super(initial ?? <E>[]);

  @override
  int get length => value.length;

  @override
  set length(int newLength) {
    super.value.length = newLength;
    refresh();
  }

  @override
  E operator [](int index) => value[index];

  @override
  void operator []=(int index, E val) {
    super.value[index] = val;
    refresh();
  }

  @override
  void add(E element) {
    super.value.add(element);
    refresh();
  }

  @override
  void addAll(Iterable<E> iterable) {
    super.value.addAll(iterable);
    refresh();
  }

  /// GetX API: replace the whole content.
  void assignAll(Iterable<E> iterable) {
    super.value
      ..clear()
      ..addAll(iterable);
    refresh();
  }
}

extension RxListExtension<E> on List<E> {
  /// `<E>[].obs` -> RxList<E> (declared before RxTExtension so it wins for lists)
  RxList<E> get obs => RxList<E>(List<E>.from(this));
}

/// Reactive map. Unlike the generic [Rx], this IS a [Map] (mirrors GetX's
/// RxMap) so callers can use `[]`, `[]=`, `clear()`, `values`, etc. directly,
/// and it is assignable to `Map<K,V>`. Declared before [RxTExtension] so
/// `.obs` on a map resolves to this type rather than the generic `Rx<Map>`.
class RxMap<K, V> extends Rx<Map<K, V>> with MapMixin<K, V> {
  RxMap([Map<K, V>? initial]) : super(initial ?? <K, V>{});

  @override
  V? operator [](Object? key) => value[key as K];
  @override
  void operator []=(K key, V newValue) {
    value[key] = newValue;
    refresh();
  }

  @override
  V? remove(Object? key) {
    final removed = value.remove(key);
    refresh();
    return removed;
  }

  @override
  void clear() {
    value.clear();
    refresh();
  }

  @override
  Iterable<K> get keys => value.keys;

  @override
  int get length => value.length;
}

extension RxMapExtension<K, V> on Map<K, V> {
  /// `{}.obs` -> RxMap<K,V> (declared before RxTExtension so it wins for maps)
  RxMap<K, V> get obs => RxMap<K, V>(Map<K, V>.from(this));
}

extension RxTExtension<T> on T {
  /// `something.obs` -> Rx<T> (generic fallback; map/list extensions win first)
  Rx<T> get obs => Rx<T>(this);
}

extension RxBoolToggle on Rx<bool> {
  void toggle() => value = !value;
}

/// Rebuilds its builder whenever any Rx read inside it changes.
class Obx extends StatefulWidget {
  final Widget Function() builder;
  const Obx(this.builder, {super.key});

  @override
  State<Obx> createState() => _ObxState();
}

class _ObxState extends State<Obx> {
  final Set<Listenable> _subscriptions = <Listenable>{};

  void _onChange() {
    if (mounted) setState(() {});
  }

  void _track(Listenable l) {
    if (_subscriptions.add(l)) {
      l.addListener(_onChange);
    }
  }

  @override
  void dispose() {
    for (final l in _subscriptions) {
      l.removeListener(_onChange);
    }
    _subscriptions.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final previous = rxProxy;
    rxProxy = _track;
    try {
      return widget.builder();
    } finally {
      rxProxy = previous;
    }
  }
}

// ---------------------------------------------------------------------------
// Controller layer: GetxController, GetxService, GetBuilder
// ---------------------------------------------------------------------------

/// Controller base. `update()` triggers every GetBuilder bound to it.
abstract class GetxController extends ChangeNotifier {
  bool _initialized = false;
  bool _closed = false;

  /// Called once, before the first build that uses this controller.
  void onInit() {}

  /// Called after the first frame (GetX semantics approximation).
  void onReady() {}

  /// Called when the controller is removed (Get.delete / GetBuilder dispose).
  void onClose() {}

  /// Rebuild all GetBuilder widgets bound to this controller.
  void update([List<Object>? ids, bool condition = true]) {
    if (condition && !_closed) notifyListeners();
  }

  void _ensureInit() {
    if (_initialized) return;
    _initialized = true;
    onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_closed) onReady();
    });
  }

  void _close() {
    if (_closed) return;
    _closed = true;
    onClose();
    dispose();
  }
}

/// Long-lived service base (GetX API compat). Same lifecycle as controller.
abstract class GetxService extends GetxController {}

/// Type+tag keyed dependency registry (mirrors Get.put/Get.delete).
String _regKey(Type t, [String? tag]) => '$t${tag ?? ''}';
final Map<String, GetxController> _registry = <String, GetxController>{};

/// Rebuilds `builder(controller)` whenever the controller calls update().
class GetBuilder<T extends GetxController> extends StatefulWidget {
  final T? init;
  final String? tag;
  final Widget Function(T controller) builder;
  const GetBuilder({super.key, this.init, this.tag, required this.builder});

  @override
  State<GetBuilder<T>> createState() => _GetBuilderState<T>();
}

class _GetBuilderState<T extends GetxController> extends State<GetBuilder<T>> {
  late T _controller;
  bool _owns = false;

  @override
  void initState() {
    super.initState();
    final key = _regKey(T, widget.tag);
    final registered = _registry[key];
    if (registered is T) {
      _controller = registered;
    } else if (widget.init != null) {
      _controller = widget.init!;
      _registry[key] = _controller;
      _owns = true;
    } else {
      throw FlutterError(
          'GetBuilder<$T>: no registered instance and no init provided');
    }
    _controller._ensureInit();
  }

  @override
  void dispose() {
    final key = _regKey(T, widget.tag);
    if (_owns && identical(_registry[key], _controller)) {
      _registry.remove(key);
      _controller._close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) => widget.builder(_controller),
    );
  }
}

// ---------------------------------------------------------------------------
// i18n: Translations + .tr
// ---------------------------------------------------------------------------

/// Base class for the app translation table (GetX API compat).
abstract class Translations {
  Map<String, Map<String, String>> get keys;
}

/// Static translation store consulted by the `.tr` extension.
class AppTranslations {
  AppTranslations._();

  static Map<String, Map<String, String>> _keys = {};
  static Locale locale = const Locale('zh', 'CN');

  static void init(Translations translations, Locale initialLocale) {
    _keys = translations.keys;
    locale = initialLocale;
  }

  static String translate(String key) {
    final full = '${locale.languageCode}_${locale.countryCode ?? ''}';
    return _keys[full]?[key] ?? _keys[locale.languageCode]?[key] ?? key;
  }
}

extension TrExtension on String {
  /// Translate this key with the current locale table.
  String get tr => AppTranslations.translate(this);
}

// ---------------------------------------------------------------------------
// Routing: GetPage + GetMaterialApp
// ---------------------------------------------------------------------------

/// Named-route table entry (GetX API compat).
class GetPage {
  final String name;
  final Widget Function() page;
  const GetPage({required this.name, required this.page});
}

/// Thin MaterialApp wrapper: wires the global navigator key, converts
/// getPages to onGenerateRoute, and supports Get.appUpdate/updateLocale.
class GetMaterialApp extends StatefulWidget {
  final bool debugShowCheckedModeBanner;
  final String title;
  final ThemeData? theme;
  final Translations? translations;
  final Locale? locale;
  final String? initialRoute;
  final List<GetPage>? getPages;
  final TransitionBuilder? builder;
  final Widget? home;

  const GetMaterialApp({
    super.key,
    this.debugShowCheckedModeBanner = true,
    this.title = '',
    this.theme,
    this.translations,
    this.locale,
    this.initialRoute,
    this.getPages,
    this.builder,
    this.home,
  });

  @override
  State<GetMaterialApp> createState() => _GetMaterialAppState();
}

class _GetMaterialAppState extends State<GetMaterialApp> {
  @override
  void initState() {
    super.initState();
    if (widget.translations != null) {
      AppTranslations.init(
          widget.translations!, widget.locale ?? AppTranslations.locale);
    } else if (widget.locale != null) {
      AppTranslations.locale = widget.locale!;
    }
    _appState = this;
  }

  @override
  void dispose() {
    if (identical(_appState, this)) _appState = null;
    super.dispose();
  }

  void rebuild() {
    if (mounted) setState(() {});
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    final pages = widget.getPages;
    if (pages == null) return null;
    for (final p in pages) {
      if (p.name == settings.name) {
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => p.page(),
        );
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: Nav.key,
      debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
      title: widget.title,
      theme: widget.theme,
      locale: AppTranslations.locale,
      initialRoute: widget.initialRoute,
      onGenerateRoute: _onGenerateRoute,
      builder: widget.builder,
      home: widget.home,
    );
  }
}

// ---------------------------------------------------------------------------
// Get facade: navigation / dialogs / registry / app-level utilities
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// Get facade — top-level declarations mirroring package:get's exported API.
// Code imports this file `as Get;` and calls `Get.put(...)` etc., so the
// members MUST be top-level (not static methods of a class) for the prefixed
// `Get.x` lookup to resolve. Backed by Nav (global navigator key) + registry.
// ---------------------------------------------------------------------------

/// Holds a reference to the root GetMaterialApp state (for appUpdate / updateLocale).
_GetMaterialAppState? _appState;

// ---- dependency registry ----

/// Register (or replace) the singleton for T (optionally namespaced by [tag]).
T put<T>(T dependency, {String? tag}) {
  if (dependency is GetxController) {
    final key = _regKey(T, tag);
    final old = _registry[key];
    if (old != null && !identical(old, dependency)) old._close();
    _registry[key] = dependency;
    dependency._ensureInit();
  }
  return dependency;
}

/// Find the registered singleton for T (throws if absent).
T find<T>({String? tag}) {
  final dep = _registry[_regKey(T, tag)];
  if (dep is T) return dep as T;
  throw FlutterError('Get.find<$T>: not registered');
}

/// Remove and close the registered singleton for T.
void delete<T>({String? tag}) {
  final dep = _registry.remove(_regKey(T, tag));
  dep?._close();
}

// ---- navigation (delegates to Nav) ----

/// Route arguments (GetX types this as `dynamic`).
dynamic get arguments => Nav.arguments;

Future<T?> toNamed<T>(String name, {Object? arguments, Object? result}) =>
    Nav.toNamed<T>(name, arguments: arguments);

Future<T?> offNamed<T>(String name, {Object? arguments, Object? result}) =>
    Nav.offNamed<T>(name, arguments: arguments);

Future<T?> offAllNamed<T>(String name, {Object? arguments, Object? result}) =>
    Nav.offAllNamed<T>(name, arguments: arguments);

Future<T?> offAndToNamed<T>(String name,
        {Object? arguments, Object? result}) =>
    Nav.offAndToNamed<T>(name, arguments: arguments);

void back<T extends Object?>({Object? result}) => Nav.back<T>(result as T?);

// ---- dialogs / snackbars ----

/// Show a dialog with a pre-built widget (GetX signature).
Future<T?> dialog<T>(Widget child, {bool barrierDismissible = true}) {
  final ctx = Nav.context;
  if (ctx == null) return Future.value(null);
  return showDialog<T>(
    context: ctx,
    barrierDismissible: barrierDismissible,
    builder: (_) => child,
  );
}

void snackbar(String title, String message,
    {Color? backgroundColor, Widget? icon}) {
  Nav.snackbar(title, message, backgroundColor: backgroundColor);
}

// ---- app-level utilities ----

/// Rebuild the whole app (root setState).
void appUpdate() => _appState?.rebuild();

/// Change the app locale and rebuild.
void updateLocale(Locale locale) {
  AppTranslations.locale = locale;
  _appState?.rebuild();
}

BuildContext get context => Nav.context!;

double get width => Nav.width;

double get height {
  final ctx = Nav.context;
  if (ctx == null) return 0;
  return MediaQuery.sizeOf(ctx).height;
}

// Private top-level delegates. They exist because a static method named
// `put` cannot call the top-level `put` of the same name (it would resolve to
// itself and recurse). A top-level helper has no such shadowing.
T _putDelegate<T>(T dependency, {String? tag}) => put(dependency, tag: tag);
T _findDelegate<T>({String? tag}) => find<T>(tag: tag);
void _deleteDelegate<T>({String? tag}) => delete<T>(tag: tag);
Future<T?> _toNamedDelegate<T>(String name,
        {Object? arguments, Object? result}) =>
    toNamed<T>(name, arguments: arguments, result: result);
Future<T?> _offNamedDelegate<T>(String name,
        {Object? arguments, Object? result}) =>
    offNamed<T>(name, arguments: arguments, result: result);
Future<T?> _offAllNamedDelegate<T>(String name,
        {Object? arguments, Object? result}) =>
    offAllNamed<T>(name, arguments: arguments, result: result);
Future<T?> _offAndToNamedDelegate<T>(String name,
        {Object? arguments, Object? result}) =>
    offAndToNamed<T>(name, arguments: arguments, result: result);
void _backDelegate<T extends Object?>({Object? result}) =>
    back<T>(result: result);
Future<T?> _dialogDelegate<T>(Widget child,
        {bool barrierDismissible = true}) =>
    dialog<T>(child, barrierDismissible: barrierDismissible);
void _snackbarDelegate(String title, String message,
        {Color? backgroundColor, Widget? icon}) =>
    snackbar(title, message, backgroundColor: backgroundColor);
void _appUpdateDelegate() => appUpdate();
void _updateLocaleDelegate(Locale locale) => updateLocale(locale);
BuildContext get _contextDelegate => context;
double get _widthDelegate => width;
double get _heightDelegate => height;

/// ---------------------------------------------------------------------------
/// `Get` facade object (mirrors package:get's exported `Get` instance).
/// ---------------------------------------------------------------------------
/// Files that imported package:get WITHOUT a prefix (e.g. `import
/// 'package:get/get.dart';`) call `Get.put(...)`, `Get.arguments`, etc. and
/// expect a top-level `Get` symbol. This class provides it by delegating to
/// the top-level functions above. Files that import this shim `as Get` use the
/// top-level functions directly — both styles resolve.
class Get {
  Get._();

  static T put<T>(T dependency, {String? tag}) =>
      _putDelegate(dependency, tag: tag);
  static T find<T>({String? tag}) => _findDelegate<T>(tag: tag);
  static void delete<T>({String? tag}) => _deleteDelegate<T>(tag: tag);

  static dynamic get arguments => Nav.arguments;

  static Future<T?> toNamed<T>(String name,
          {Object? arguments, Object? result}) =>
      _toNamedDelegate<T>(name, arguments: arguments, result: result);
  static Future<T?> offNamed<T>(String name,
          {Object? arguments, Object? result}) =>
      _offNamedDelegate<T>(name, arguments: arguments, result: result);
  static Future<T?> offAllNamed<T>(String name,
          {Object? arguments, Object? result}) =>
      _offAllNamedDelegate<T>(name, arguments: arguments, result: result);
  static Future<T?> offAndToNamed<T>(String name,
          {Object? arguments, Object? result}) =>
      _offAndToNamedDelegate<T>(name, arguments: arguments, result: result);

  static void back<T extends Object?>({Object? result}) =>
      _backDelegate<T>(result: result);

  static Future<T?> dialog<T>(Widget child,
          {bool barrierDismissible = true}) =>
      _dialogDelegate<T>(child, barrierDismissible: barrierDismissible);

  static void snackbar(String title, String message,
          {Color? backgroundColor, Widget? icon}) =>
      _snackbarDelegate(title, message, backgroundColor: backgroundColor);

  static void appUpdate() => _appUpdateDelegate();
  static void updateLocale(Locale locale) => _updateLocaleDelegate(locale);

  static BuildContext get context => _contextDelegate;
  static double get width => _widthDelegate;
  static double get height => _heightDelegate;
}
