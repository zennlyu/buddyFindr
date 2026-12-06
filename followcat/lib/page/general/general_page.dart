import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_pickers.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';
import 'package:followcat/common/language.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../util/f_route.dart';
import 'general_logic.dart';

class GeneralPage extends StatefulWidget {
  const GeneralPage({super.key});

  @override
  State<GeneralPage> createState() => _GeneralPageState();
}

class _GeneralPageState extends State<GeneralPage> {
  final GeneralLogic logic = GeneralLogic();

  @override
  void initState() {
    super.initState();
    logic.start();
  }

  @override
  void dispose() {
    logic.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
        animation: logic,
        builder: (context, _) => Scaffold(
            backgroundColor: FColor.white,
            appBar: const FAppBar(title: 'General'),
            body: AnimatedBuilder(
              animation: logic,
              builder: (context, _) => SingleChildScrollView(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _item('About', '', () {
                    FRoute.push(FRoute.about);
                  }),
                  _item('Units of Measure'.tr, logic.unit.value, () {
                    FPickers.showUnit(context,
                        onResult: (v) => logic.setUnit(v));
                  }),
                  _itemSwitch('Pet Location on Map', logic.petOnMap.value, () {
                    logic.setPetOnMap();
                  }),
                  BottomLine(margin: EdgeInsets.only(left: 20.w, right: 20.w)),
                  _itemSwitch('Chat Notifications', logic.chatNotic.value, () {
                    logic.setChatNotic();
                  }),
                  BottomLine(margin: EdgeInsets.only(left: 20.w, right: 20.w)),
                  // _itemSwitch(
                  //     'Followcat Official Feeds', logic.followcatFeeds.value,
                  //     () {
                  //   logic.setFollowcatFeeds();
                  // }),
                  // BottomLine(margin: EdgeInsets.only(left: 20.w, right: 20.w)),
                  // _itemSwitch('Email Subscription', logic.emailSub.value, () {
                  //   logic.setEmailSub();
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
                  const Icon(Icons.keyboard_arrow_right,
                      size: 20, color: FColor.textHint),
                ],
              ),
              const BottomLine(),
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
