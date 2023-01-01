import 'package:followcat/page/home/home_page.dart';
import 'package:followcat/util/f_route.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:event_bus/event_bus.dart';
import 'package:oktoast/oktoast.dart';

import 'base_widget/f_tips.dart';
import 'common/language.dart';
import 'common/storage_manager.dart';
import 'common/theme.dart';
import 'data/base_data.dart';
import 'data/user_data.dart';
import 'model/breed_info.dart';
import 'network/composer/f_composer.dart';
import 'network/composer/f_request_callback.dart';
import 'network/service/f_service.dart';
import 'util/firebase_util.dart';
import 'util/websocket_manager.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

EventBus eventBus = EventBus();

main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
  await FirebaseCrashlytics.instance
      .setCrashlyticsCollectionEnabled(!kDebugMode);
  await FirebaseAnalytics().setAnalyticsCollectionEnabled(true);
  await StorageManager.init();
  await UserData().getToken();
  WebSocketManager.init();
  CollarWebSocketManager.init();
  FirebaseUtil firebaseUtil = Get.put(FirebaseUtil());
  await firebaseUtil.init();

  BaseData().breedInfo = await FComposer.compose(
      FService.breeds(),
      FRequestCallback(parse: (data) {
        return BreedInfo.fromJson(data); })
  );

  print(BaseData().breedInfo);

  FService.fcmToken();

  runApp(
    ScreenUtilInit(
        designSize: Size(390, 844),
        builder: () => OKToast(child: GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'FOLLOWCAT',
          theme: amsTheme,
          translations: Language(),
          locale: Language.getLocale(),
          initialRoute: FRoute.splash,
          getPages: FRoute.getPages,
          builder: EasyLoading.init(),
        ))),
  );
}