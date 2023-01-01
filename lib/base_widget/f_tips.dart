import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:oktoast/oktoast.dart';

class FTips{
  static void toast(String title, {int durationTime = 2,Color backgroundColor, Color textColor, ToastGravity gravity = ToastGravity.CENTER}) {
    if (title.isEmpty || title == null) {
      return;
    }
    showToast(
      title,
      position: ToastPosition.center,
      textStyle: const TextStyle(
          fontSize: 14,
          color:Color(0xffffffff),
          fontWeight: FontWeight.normal,
          decoration: TextDecoration.none),
      textPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      radius: 10.0,
      duration: Duration(seconds: durationTime),
      backgroundColor:Color(0x80000000),
    );
  }

  static void snackBar(String title, String message){
    Get.snackbar(
      title??'',
      message??'',
      icon: Padding(
        padding: EdgeInsets.only(left: 12),
        child: Icon(Icons.error,color: Colors.red,),
      ),
      backgroundColor: Colors.black,
    );
  }
}

class FLoading{
  static void init(){
    EasyLoading.instance
      ..displayDuration = const Duration(milliseconds: 2000)
      ..indicatorType = EasyLoadingIndicatorType.fadingCircle
      ..loadingStyle = EasyLoadingStyle.dark
      ..indicatorSize = 45.0
      ..radius = 10.0
      ..progressColor = Colors.white
      ..backgroundColor = Colors.black
      ..indicatorColor = Colors.white
      ..textColor = Colors.white
      ..maskColor = Colors.blue.withOpacity(0.5)
      ..userInteractions = true
      ..dismissOnTap = false;
  }
  static void show({String msg}){
return;
    EasyLoading.show(status: 'Loading...'.tr);
  }
  static void dismiss(){
    EasyLoading.dismiss();
  }
}

