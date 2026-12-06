import 'package:followcat/util/f_route.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:followcat/core/config/demo_config.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:oktoast/oktoast.dart';

import 'common/language.dart';
import 'common/storage_manager.dart';
import 'common/theme.dart';
import 'data/app_state.dart';
import 'data/breed_catalog.dart';
import 'data/auth_controller.dart';
import 'model/breed_info.dart';
import 'network/composer/f_composer.dart';
import 'network/composer/f_request_callback.dart';
import 'network/service/f_service.dart';
import 'util/firebase_util.dart';
import 'util/websocket_manager.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:followcat/core/app_log.dart';

main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The transport layer reports failures through these callbacks instead of
  // importing widgets itself.
  FComposer.onError = (message) => FTips.toast(message);
  FComposer.onLoadingDismiss = FLoading.dismiss;
  // Firebase requires platform config (GoogleService-Info.plist / google-services.json)
  // that is absent in demo mode — skip it so the app launches keyless.
  if (!DemoConfig.enabled) {
    await Firebase.initializeApp();
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
    await FirebaseCrashlytics.instance
        .setCrashlyticsCollectionEnabled(kDebugMode);
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
  }
  await StorageManager.init();
  await AuthController().getToken();
  WebSocketManager.init();
  CollarWebSocketManager.init();
  if (!DemoConfig.enabled) {
    FirebaseUtil firebaseUtil = Get.put(FirebaseUtil());
    await firebaseUtil.init();
  }

  BreedCatalog().info = await FComposer.compose(FService.breeds(),
          FRequestCallback(parse: (data) {
        return BreedInfo.fromJson(data);
      })) ??
      BreedInfo(cat: [], dog: [], catModels: [], dogModels: []);

  AppLog.d(BreedCatalog().info);

  FService.fcmToken();

  runApp(
    ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, child) => OKToast(
            child: AnimatedBuilder(
                animation: AppState(),
                builder: (context, _) => GetMaterialApp(
                      debugShowCheckedModeBanner: false,
                      title: 'FOLLOWCAT',
                      theme: amsTheme,
                      translations: Language(),
                      locale: Language.getLocale(),
                      initialRoute: FRoute.splash,
                      getPages: FRoute.getPages,
                      builder: EasyLoading.init(),
                    )))),
  );
}
