import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_pickers.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/common/storage_manager.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../base_widget/logout_bottom_sheet.dart';
import '../../util/f_route.dart';
import 'general_logic.dart';

class GeneralPage extends StatelessWidget {
  final logic = Get.put(GeneralLogic());

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralLogic>(
        init: GeneralLogic(),
        builder: (ctrl) => Scaffold(
            backgroundColor: Colors.white,
            appBar: FAppBar(title: 'General'),
            body: Obx(
              () => SingleChildScrollView(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _item('About', '', () {
                    FRoute.push(FRoute.about);
                  }),
                  _item('Units of Measure'.tr, ctrl.unit.value, () {
                    FPickers.showUnit(context,
                        onResult: (v) => ctrl.setUnit(v));
                  }),
                  _itemSwitch('Pet Location on Map', ctrl.petOnMap.value, () {
                    ctrl.setPetOnMap();
                  }),
                  BottomLine(margin: EdgeInsets.only(left: 20.w, right: 20.w)),
                  _itemSwitch('Chat Notifications', ctrl.chatNotic.value, () {
                    ctrl.setChatNotic();
                  }),
                  BottomLine(margin: EdgeInsets.only(left: 20.w, right: 20.w)),
                  // _itemSwitch(
                  //     'Followcat Official Feeds', ctrl.followcatFeeds.value,
                  //     () {
                  //   ctrl.setFollowcatFeeds();
                  // }),
                  // BottomLine(margin: EdgeInsets.only(left: 20.w, right: 20.w)),
                  // _itemSwitch('Email Subscription', ctrl.emailSub.value, () {
                  //   ctrl.setEmailSub();
                  // }),
                  // BottomLine(margin: EdgeInsets.only(left: 20.w, right: 20.w)),
                ],
              )),
            )));
  }

  _item(String title, String value, GestureTapCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
          padding: EdgeInsets.only(left: 20.w, right: 20.w),
          alignment: Alignment.centerLeft,
          height: 70,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                children: [
                  Expanded(child: Text(title, style: FStyle.getBTS(16.sp))),
                  Text(value,
                      style:
                          FStyle.getBTS(16.sp, color: FColor.colorGray808080)),
                  SizedBox(width: 10.w),
                  Icon(Icons.keyboard_arrow_right,
                      size: 20, color: FColor.textHint),
                ],
              ),
              BottomLine(),
            ],
          )),
    );
  }

  _itemSwitch(String title, bool value, GestureTapCallback tap) {
    return Container(
      padding: EdgeInsets.only(left: 20.w, right: 20.w),
      alignment: Alignment.centerLeft,
      height: 70,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
              child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: FStyle.getBTS(16.sp)),
              // Text(hint,style: FStyle.getHTS(12.sp)),
            ],
          )),
          SizedBox(width: 10.w),
          GestureDetector(
            onTap: tap,
            child: Image.asset(
                value
                    ? "assets/icons_v2.1/swtich_on_blue.png"
                    : "assets/icons_v2.1/swtich_off_blue.png",
                width: 50,
                height: 42),
          )
          // Switch(value: value, onChanged: onChanged,activeColor: FColor.textClick)
        ],
      ),
    );
  }
}
