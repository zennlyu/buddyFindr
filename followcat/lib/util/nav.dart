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
import 'package:go_router/go_router.dart';

/// Global navigator key. Set in main.dart's MaterialApp.router via
/// `navigatorKey: Nav.key`. Allows logic classes to navigate without a
/// BuildContext (mirroring GetX's context-free API).
class Nav {
  Nav._();

  static final GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();

  /// The GoRouter owned by GetMaterialApp. Set for the app's lifetime.
  static GoRouter? router;

  /// The current navigator state, or null if not yet mounted.
  static NavigatorState? get state => key.currentState;

  /// The current BuildContext, or null if the navigator is not mounted.
  static BuildContext? get context => key.currentContext;

  /// Show a dialog on the root navigator (used by non-widget services).
  static Future<T?> dialog<T>(Widget child) {
    final ctx = context;
    if (ctx == null) return Future<T?>.value();
    return showDialog<T>(context: ctx, builder: (_) => child);
  }

  /// Push a named route with optional arguments. Mirrors Nav.toNamed.
  /// Returns a Future that completes with the result popped from the route.
  static Future<T?> toNamed<T>(String name, {Object? arguments}) {
    final r = router;
    if (r == null) return Future.value(null);
    return r.push<T>(name, extra: arguments);
  }

  /// Push a named route and remove the current route. Mirrors Nav.offNamed.
  static Future<T?> offNamed<T>(String name, {Object? arguments}) {
    final r = router;
    if (r == null) return Future.value(null);
    return r.pushReplacement<T>(name, extra: arguments);
  }

  /// Push a named route and remove all previous routes. Mirrors
  /// Nav.offAllNamed. Useful for login/logout flow resets.
  static Future<T?> offAllNamed<T>(String name, {Object? arguments}) {
    final r = router;
    if (r == null) return Future.value(null);
    r.go(name, extra: arguments);
    return Future.value(null);
  }

  /// Push a named route, remove the current route, then land on the new one.
  /// Mirrors Nav.offAndToNamed.
  static Future<T?> offAndToNamed<T>(String name, {Object? arguments}) {
    final r = router;
    if (r == null) return Future.value(null);
    return r.pushReplacement<T>(name, extra: arguments);
  }

  /// Pop the top route, optionally returning a result. Mirrors Nav.back.
  static void back<T extends Object?>([T? result]) {
    state?.pop<T>(result);
  }

  /// The arguments passed to the current route. Mirrors Nav.arguments.
  /// Returns null if there are no arguments or the route stack is empty.
  static Object? get arguments =>
      router?.routerDelegate.currentConfiguration.extra;

  /// The screen width. Mirrors Nav.width.
  static double get width {
    final ctx = context;
    if (ctx == null) return 0;
    return MediaQuery.sizeOf(ctx).width;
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
}
