import 'package:flutter/material.dart';
import 'package:kumi_popup_window/kumi_popup_window.dart';

import '../common/f_color.dart';
import 'button_widget.dart';
import 'package:followcat/core/app_log.dart';

// PopupWindow is the single owner of the kumi popup chrome (barrier colour,
// dismiss flags, animation, logging). Screens pass only their content builder.
class PopupWindow {
  static void showSheet(
    BuildContext context,
    WidgetBuilder builder, {
    bool clickOutDismiss = false,
    bool clickBackDismiss = false,
    double offsetY = 0,
  }) {
    showPopupWindow(
      context,
      gravity: KumiPopupGravity.center,
      bgColor: Colors.grey.withValues(alpha: 0.5),
      clickOutDismiss: clickOutDismiss,
      clickBackDismiss: clickBackDismiss,
      customAnimation: false,
      customPop: false,
      customPage: false,
      underStatusBar: false,
      underAppBar: true,
      offsetY: offsetY,
      childSize: const Size(0, 0),
      duration: const Duration(milliseconds: 200),
      onShowStart: (pop) => AppLog.d('showStart'),
      onShowFinish: (pop) => AppLog.d('showFinish'),
      onDismissStart: (pop) => AppLog.d('dismissStart'),
      onDismissFinish: (pop) => AppLog.d('dismissFinish'),
      onClickOut: (pop) => AppLog.d('onClickOut'),
      onClickBack: (pop) => AppLog.d('onClickBack'),
      childFun: (pop) => builder(context),
    );
  }

  static void show(BuildContext context, Widget child,
      {bool clickBackDismiss = true}) {
    showSheet(context, (pop) {
      return Container(
          margin: const EdgeInsets.symmetric(horizontal: 38),
          width: double.infinity,
          decoration: BoxDecoration(
            color: FColor.white,
            borderRadius: BorderRadius.circular(20),
          ),
          height: 160,
          child: child);
    }, clickOutDismiss: clickBackDismiss, clickBackDismiss: clickBackDismiss);
  }

  static void loginError(BuildContext context, String error) {
    showSheet(context, (pop) {
      return ButtonWidget(
        color: FColor.colorBlack4D4D4D,
        radius: 20,
        margin: const EdgeInsets.only(left: 36, right: 36, bottom: 8),
        title: error,
        style: FStyle.getBTS(18, color: const Color(0xFFF3693E)),
      );
    }, clickOutDismiss: true, clickBackDismiss: true, offsetY: -70);
  }
}
