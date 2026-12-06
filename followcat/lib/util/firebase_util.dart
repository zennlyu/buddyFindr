import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:followcat/core/config/demo_config.dart';
import 'package:followcat/core/event_bus.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/compat/getx_shim.dart';

class FirebaseUtil extends GetxService {
  static final FirebaseUtil _instance = FirebaseUtil._();
  factory FirebaseUtil() {
    return _instance;
  }

  FirebaseUtil._() : super();
  late FirebaseMessaging _firebaseMessaging;
  late FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;
  int localMsgId = 1;

  init() async {
    await initFCM();
    await initLocalNotification();
  }

  initFCM() async {
    // init push message
    if (DemoConfig.enabled) return; // no Firebase in demo mode
    await Firebase.initializeApp();
    _firebaseMessaging = FirebaseMessaging.instance;

    await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    await _firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: true, // Required to display a heads up notification
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      AppLog.d("onMessage: ${message.data}");
      AppLog.d("onMessage: ${message.sentTime}");

      AppLog.d("onMessage: ${message.notification?.title}");
      if (message.notification != null) {
        var notification = message.notification;
        showLocalNotification(
            notification?.title ?? '', notification?.body ?? '', '');
        eventBus.fire(message);
      }
    });
  }

  Future<String> getFCMToken() async {
    //return 'eVQgZVvVRwmBSH009l6xQB:APA91bH8IcC74WstnL6cO-ZG3K75H7rYzc9WYXqMWE4thTMYTqa8UijiYPhG3hwtxr1QfjI35Y3FSpubHVdI2MyGJi7Yq78lrmhogY8p77PDz6jZfj-H91-gKyhrvJIY4pWR5vEpoP7b';
    return await _firebaseMessaging.getToken() ?? '';
  }

  initLocalNotification() async {
    _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    // initialise the plugin. app_icon needs to be a added as a drawable resource to the Android head project

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings();

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );
    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        await onSelectNotification(response.payload ?? '');
      },
    );
  }

  Future<void> onSelectNotification(String payload) async {
    AppLog.d('notification payload: $payload');
    //Get.offAllNamed('/dashboard');
  }

  Future<void> showLocalNotification(
      String title, String body, String payload) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'followcat channel id',
      'followcat channel name',
      channelDescription: 'followcat channel description',
      importance: Importance.max,
    );

    const DarwinNotificationDetails iosPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iosPlatformChannelSpecifics,
    );
    await _flutterLocalNotificationsPlugin.show(
      localMsgId++,
      title,
      body,
      platformChannelSpecifics,
    );
  }
}
