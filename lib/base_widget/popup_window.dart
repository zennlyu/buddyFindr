import 'package:flutter/material.dart';
import 'package:kumi_popup_window/kumi_popup_window.dart';

import '../common/f_color.dart';
import 'button_widget.dart';
import 'package:followcat/core/app_log.dart';

class PopupWindow {
  static void show(BuildContext context, Widget child,
      {bool clickBackDismiss = true}) {
    showPopupWindow(
      context,
      gravity: KumiPopupGravity.center,
      bgColor: Colors.grey.withValues(alpha: 0.5),
      clickOutDismiss: clickBackDismiss,
      clickBackDismiss: clickBackDismiss,
      customAnimation: false,
      customPop: false,
      customPage: false,
      underStatusBar: false,
      underAppBar: true,
      // offsetX: 0,
      // offsetY: 0,
      childSize: Size(0, 0),
      duration: Duration(milliseconds: 200),
      onShowStart: (pop) {
        AppLog.d("showStart");
      },
      onShowFinish: (pop) {
        AppLog.d("showFinish");
      },
      onDismissStart: (pop) {
        AppLog.d("dismissStart");
      },
      onDismissFinish: (pop) {
        AppLog.d("dismissFinish");
      },
      onClickOut: (pop) {
        AppLog.d("onClickOut");
      },
      onClickBack: (pop) {
        AppLog.d("onClickBack");
      },
      childFun: (pop) {
        return Container(
            margin: const EdgeInsets.symmetric(horizontal: 38),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            height: 160,
            child: child);
      },
    );
  }

  static void loginError(BuildContext context, String error) {
    showPopupWindow(
      context,
      gravity: KumiPopupGravity.center,
      bgColor: Colors.grey.withValues(alpha: 0.5),
      clickOutDismiss: true,
      clickBackDismiss: true,
      customAnimation: false,
      customPop: false,
      customPage: false,
      underStatusBar: false,
      underAppBar: true,
      // offsetX: 0,
      offsetY: -70,
      childSize: Size(0, 0),
      duration: Duration(milliseconds: 200),
      onShowStart: (pop) {
        AppLog.d("showStart");
      },
      onShowFinish: (pop) {
        AppLog.d("showFinish");
      },
      onDismissStart: (pop) {
        AppLog.d("dismissStart");
      },
      onDismissFinish: (pop) {
        AppLog.d("dismissFinish");
      },
      onClickOut: (pop) {
        AppLog.d("onClickOut");
      },
      onClickBack: (pop) {
        AppLog.d("onClickBack");
      },
      childFun: (pop) {
        return ButtonWidget(
          color: FColor.colorBlack4D4D4D,
          radius: 20,
          margin: EdgeInsets.only(left: 36, right: 36, bottom: 8),
          title: error,
          style: FStyle.getBTS(18, color: Color(0xFFF3693E)),
        );
      },
    );
  }
}
