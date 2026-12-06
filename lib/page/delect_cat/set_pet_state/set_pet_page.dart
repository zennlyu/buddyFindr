import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kumi_popup_window/kumi_popup_window.dart';

import '../../../base_widget/border_widget.dart';
import '../../../base_widget/button_widget.dart';
import '../../../common/f_color.dart';
import 'package:followcat/core/app_log.dart';

class SetPetStateBottomSheet {
  static void show(BuildContext context, Function callBack) {
    showPopupWindow(
      context,
      gravity: KumiPopupGravity.center,
      bgColor: Colors.grey.withValues(alpha: 0.5),
      clickOutDismiss: false,
      clickBackDismiss: false,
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
            height: 180,
            child: SetPetState(callBack));
      },
    );
  }
}

class SetPetState extends StatelessWidget {
  Function callbackT;
  String value = '';

  SetPetState(this.callbackT, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text("Edit Bubble",
                textAlign: TextAlign.center,
                style: FStyle.getBTS(
                  14,
                )),
            Container(
                height: 40,
                margin: EdgeInsets.only(top: 10),
                child: BorderWidget(
                    margin: EdgeInsets.only(left: 20.w, right: 20.w),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: FColor.colorGrayF2F2F2),
                    child: TextField(
                      onSubmitted: (v) {
                        callbackT(value);
                        Navigator.of(context).pop();
                      },
                      onChanged: (v) {
                        value = v;
                      },
                      controller: TextEditingController(),
                      textAlign: TextAlign.left,
                      style: FStyle.getBTS(14.sp),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        contentPadding: EdgeInsets.only(bottom: 10, left: 15),
                        hintStyle: FStyle.getHTS(14.sp),
                        hintText: 'Please Enter',
                      ),
                    ))),
            SizedBox(
              height: 15,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(
                  width: 100,
                  child: ButtonWidget(
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                      radius: 30,
                      margin: EdgeInsets.zero,
                      color: FColor.colorBlue6C8AF4,
                      child: Container(
                        alignment: Alignment.center,
                        height: 30,
                        width: 100,
                        child: Text("Cancel",
                            style: FStyle.getBTS(12, color: Colors.white)),
                      )),
                ),
                SizedBox(
                  width: 100,
                  child: ButtonWidget(
                      onTap: () {
                        callbackT(value);
                        Navigator.of(context).pop();
                      },
                      radius: 30,
                      margin: EdgeInsets.zero,
                      color: FColor.colorBlue6C8AF4,
                      child: Container(
                        alignment: Alignment.center,
                        height: 30,
                        width: 100,
                        child: Text("Back",
                            style: FStyle.getBTS(12, color: Colors.white)),
                      )),
                ),
              ],
            )
          ],
        ));
  }
}
