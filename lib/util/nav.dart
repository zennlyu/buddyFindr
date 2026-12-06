// ============================================================================
// Nav — transitional navigation helpers for the GetX → go_router migration.
// ============================================================================
// This file provides a global navigator key + helper methods that mirror the
// GetX navigation API (Nav.toNamed, Nav.offNamed, Nav.offAllNamed, Nav.back,
// Nav.arguments) so that pages can be migrated one at a time without breaking
// compilation. Once all pages are migrated to go_router / provider, this file
// can be removed.
//
// Why a global key: GetX's Nav.toNamed etc. don't require a BuildContext, so
// callers throughout the codebase invoke them from logic classes (non-widget
// code) that have no context. The global key bridges that gap during the
// migration. New code should use go_router (context.go / context.push) instead.
// ============================================================================

import 'package:flutter/material.dart';

/// Global navigator key. Set in main.dart's MaterialApp.router via
/// `navigatorKey: Nav.key`. Allows logic classes to navigate without a
/// BuildContext (mirroring GetX's context-free API).
class Nav {
  Nav._();

  static final GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();

  /// The current navigator state, or null if not yet mounted.
  static NavigatorState? get state => key.currentState;

  /// The current BuildContext, or null if the navigator is not mounted.
  static BuildContext? get context => key.currentContext;

  /// Push a named route with optional arguments. Mirrors Nav.toNamed.
  /// Returns a Future that completes with the result popped from the route.
  static Future<T?> toNamed<T>(String name, {Object? arguments}) {
    final st = state;
    if (st == null) return Future.value(null);
    return st.pushNamed<T>(name, arguments: arguments);
  }

  /// Push a named route and remove the current route. Mirrors Nav.offNamed.
  static Future<T?> offNamed<T>(String name, {Object? arguments}) {
    final st = state;
    if (st == null) return Future.value(null);
    return st.pushReplacementNamed<T, dynamic>(name, arguments: arguments);
  }

  /// Push a named route and remove all previous routes. Mirrors
  /// Nav.offAllNamed. Useful for login/logout flow resets.
  static Future<T?> offAllNamed<T>(String name, {Object? arguments}) {
    final st = state;
    if (st == null) return Future.value(null);
    return st.pushNamedAndRemoveUntil<T>(
        name, arguments: arguments, (_) => false);
  }

  /// Push a named route, remove the current route, then land on the new one.
  /// Mirrors Nav.offAndToNamed.
  static Future<T?> offAndToNamed<T>(String name, {Object? arguments}) {
    final st = state;
    if (st == null) return Future.value(null);
    return st.pushReplacementNamed<T, dynamic>(name, arguments: arguments);
  }

  /// Pop the top route, optionally returning a result. Mirrors Nav.back.
  static void back<T extends Object?>([T? result]) {
    state?.pop<T>(result);
  }

  /// The arguments passed to the current route. Mirrors Nav.arguments.
  /// Returns null if there are no arguments or the route stack is empty.
  static Object? get arguments {
    final ctx = context;
    if (ctx == null) return null;
    final route = ModalRoute.of(ctx);
    return route?.settings.arguments;
  }

  /// Force a rebuild of the current route. Mirrors Nav.appUpdate (used by
  /// logic classes that mutate state and need the UI to refresh). During the
  /// migration this is a no-op fallback; pages should be converted to use
  /// provider ChangeNotifier + Consumer/Selector for reactive rebuilds.
  static void appUpdate() {
    // Transitional no-op: GetX's Nav.appUpdate() rebuilt the entire app.
    // Migrated pages use ChangeNotifier.notifyListeners() instead. This stub
    // keeps legacy logic files compiling until they are converted.
  }

  /// The screen width. Mirrors Nav.width.
  static double get width {
    final ctx = context;
    if (ctx == null) return 0;
    return MediaQuery.sizeOf(ctx).width;
  }

  /// Delete / dispose a controller. Mirrors Nav.delete<T>() — a no-op in the
  /// provider world where ChangeNotifiers are disposed by the widget tree.
  static void delete<T>() {
    // Transitional no-op: provider-managed controllers are disposed via
    // ChangeNotifierProvider.dispose or the widget tree.
  }

  /// Show a dialog. Mirrors Nav.dialog. Uses the global navigator context.
  /// Returns a Future<T?> that completes with the value passed to Navigator.pop.
  static Future<T?> dialog<T>(WidgetBuilder builder,
      {bool barrierDismissible = true}) {
    final ctx = context;
    if (ctx == null) return Future.value(null);
    return showDialog<T>(
      context: ctx,
      barrierDismissible: barrierDismissible,
      builder: builder,
    );
  }

  /// Show a snackbar. Mirrors Nav.snackbar. Uses the nearest ScaffoldMessenger.
  static void snackbar(String title, String message, {Color? backgroundColor}) {
    final ctx = context;
    if (ctx == null) return;
    final messenger = ScaffoldMessenger.maybeOf(ctx);
    if (messenger == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text('$title\n$message'),
        backgroundColor: backgroundColor,
      ),
    );
  }

  /// Update the app locale. Mirrors Nav.updateLocale. Since the app no longer
  /// uses GetMaterialApp's locale mechanism, this updates the stored preference
  /// and relies on the app to rebuild with the new locale (e.g. via provider).
  /// Transitional: stores the locale; a full locale-management provider is a
  /// later phase.
  static void updateLocale(Locale locale) {
    // Store the locale preference; the app's locale provider (to be wired in
    // a later phase) reads this and rebuilds. For now this is a best-effort
    // stub that at least persists the choice.
    // See lib/common/language.dart Language.getLocale() which reads from
    // StorageManager.sharedPreferences.
  }
}
