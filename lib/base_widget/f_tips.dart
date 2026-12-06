import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:oktoast/oktoast.dart';
import 'package:followcat/common/f_color.dart';

class FTips {
  static void toast(String title,
      {int durationTime = 2, bool atBottom = false}) {
    if (title.isEmpty) {
      return;
    }
    showToast(
      title,
      position: atBottom ? ToastPosition.bottom : ToastPosition.center,
      textStyle: const TextStyle(
          fontSize: 14,
          color: FColor.white,
          fontWeight: FontWeight.normal,
          decoration: TextDecoration.none),
      textPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      radius: 10.0,
      duration: Duration(seconds: durationTime),
      backgroundColor: const Color(0x80000000),
    );
  }

  /// Shows a custom toast widget (replaces the direct fluttertoast usage).
  static void widget(Widget child,
      {int durationMs = 1500, bool atBottom = true}) {
    showToastWidget(
      child,
      duration: Duration(milliseconds: durationMs),
      position: atBottom ? ToastPosition.bottom : ToastPosition.center,
    );
  }

  static void snackBar(String title, String message) {
    Get.snackbar(
      title,
      message,
      icon: const Padding(
        padding: EdgeInsets.only(left: 12),
        child: Icon(
          Icons.error,
          color: Colors.red,
        ),
      ),
      backgroundColor: FColor.black,
    );
  }
}

class FLoading {
  static void init() {
    EasyLoading.instance
      ..displayDuration = const Duration(milliseconds: 2000)
      ..indicatorType = EasyLoadingIndicatorType.fadingCircle
      ..loadingStyle = EasyLoadingStyle.dark
      ..indicatorSize = 45.0
      ..radius = 10.0
      ..progressColor = FColor.white
      ..backgroundColor = FColor.black
      ..indicatorColor = FColor.white
      ..textColor = FColor.white
      ..maskColor = Colors.blue.withValues(alpha: 0.5)
      ..userInteractions = true
      ..dismissOnTap = false;
  }

  static void show({String? msg}) {
    EasyLoading.show(status: (msg ?? 'Loading...').tr);
  }

  static void dismiss() {
    EasyLoading.dismiss();
  }
}
