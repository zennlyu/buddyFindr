import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_disposable.dart';

import '../main.dart';

class FirebaseUtil extends GetxService {
  static FirebaseUtil _instance;
  factory FirebaseUtil() {
    if (_instance == null) {
      _instance = FirebaseUtil._();
    }
    return _instance;
  }

  FirebaseUtil._() : super();
  FirebaseMessaging _firebaseMessaging;
  FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;
  int localMsgId = 1;

   init() async {
    await initFCM();
    await initLocalNotification();
  }

   initFCM() async {
     // init push message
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
       print("onMessage: ${message.data}");
       print("onMessage: ${message.sentTime}");

       print("onMessage: ${message.notification?.title}");
       if (message.notification != null) {
         var notification = message.notification;
         showLocalNotification(notification.title, notification.body, '');
         eventBus.fire(message);
       }
     });
   }

   Future<String> getFCMToken() async {
     //return 'eVQgZVvVRwmBSH009l6xQB:APA91bH8IcC74WstnL6cO-ZG3K75H7rYzc9WYXqMWE4thTMYTqa8UijiYPhG3hwtxr1QfjI35Y3FSpubHVdI2MyGJi7Yq78lrmhogY8p77PDz6jZfj-H91-gKyhrvJIY4pWR5vEpoP7b';
     if (_firebaseMessaging != null) {
       return await _firebaseMessaging.getToken();
     } else {
       return '12345678';
     }
   }

   initLocalNotification() async {
     _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
     // initialise the plugin. app_icon needs to be a added as a drawable resource to the Android head project

     const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
     const IOSInitializationSettings initializationSettingsIOS = IOSInitializationSettings();

     final InitializationSettings initializationSettings = InitializationSettings(
       android: initializationSettingsAndroid,
       iOS: initializationSettingsIOS,
     );
     await _flutterLocalNotificationsPlugin.initialize(
       initializationSettings,
       onSelectNotification: onSelectNotification,
     );
   }

   Future<void> onSelectNotification(String payload) async {
     if (payload != null) {
       print('notification payload: $payload');
       //Get.offAllNamed('/dashboard');
     }
   }

   Future<void> showLocalNotification(String title, String body, String payload) async {
     const AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
       'followcat channel id',
       'followcat channel name',
       'followcat channel description',
       importance: Importance.max,
     );

     const IOSNotificationDetails iosPlatformChannelSpecifics = IOSNotificationDetails(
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