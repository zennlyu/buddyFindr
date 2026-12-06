import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:go_router/go_router.dart';

import 'common/language.dart';
import 'common/theme.dart';
import 'util/f_route.dart';
import 'util/nav.dart';

/// The root application: a single go_router configuration over [FRoute].
///
/// Kept alive across AppState rebuilds so navigation is not reset when the
/// locale or global state changes.
class FollowCatApp extends StatefulWidget {
  const FollowCatApp({super.key});

  @override
  State<FollowCatApp> createState() => _FollowCatAppState();
}

class _FollowCatAppState extends State<FollowCatApp> {
  late final GoRouter _router = GoRouter(
    navigatorKey: Nav.key,
    initialLocation: FRoute.splash,
    routes: <RouteBase>[
      for (final page in FRoute.getPages)
        GoRoute(
          path: page.name,
          pageBuilder: (context, state) => MaterialPage<void>(
            key: state.pageKey,
            name: state.name,
            arguments: state.extra,
            child: page.page(),
          ),
        ),
    ],
    errorBuilder: (context, state) =>
        Scaffold(body: Center(child: Text('No route for ${state.uri}'))),
  );

  @override
  void initState() {
    super.initState();
    AppTranslations.init(Language(), Language.getLocale());
    Nav.router = _router;
  }

  @override
  void dispose() {
    if (identical(Nav.router, _router)) Nav.router = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
      title: 'FOLLOWCAT',
      theme: amsTheme,
      locale: AppTranslations.locale,
      builder: EasyLoading.init(),
    );
  }
}
