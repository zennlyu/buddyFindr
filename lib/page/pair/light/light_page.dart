import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/util/f_route.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'light_logic.dart';


class LightPage extends StatelessWidget {
  final logic = Get.put(LightLogic());
  TapGestureRecognizer recognizer = TapGestureRecognizer();




  @override
  Widget build(BuildContext context) {
    // recognizer.onTap = (){
    // };
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NavBackItem(),
          SizedBox(height: 20),
          Container(
            alignment: Alignment.centerLeft,
            margin: EdgeInsets.only(left: 33),
            child: Text('Not seeing a light',style: FStyle.getBTS(36.sp),textAlign: TextAlign.center),
          ),
          SizedBox(height: 50.w),
          Container(
            alignment: Alignment.centerLeft,
            margin: EdgeInsets.only(left: 33),
            child: Text('Long click for the buttom\n or Try charging the divice for 30 mins'.tr,style: FStyle.getPTS(16.sp)),
          ),
          Container(
            alignment: Alignment.center,
            child: Image.asset('assets/icons/pair.gif'),
          ),
          Expanded(child: SizedBox()),
          ButtonWidget(
            radius: 31.w,
            height: 40.w,
            color: FColor.colorBlue6C8AF4,
            margin: EdgeInsets.symmetric(horizontal: 26.w),
            title: 'Got it'.tr,
            onTap: (){
              Get.back();
            },
          ),
          Container(
              alignment: Alignment.centerLeft,
              margin: EdgeInsets.only(left: 33),
              padding: EdgeInsets.only(
                top: 10.w,
                bottom: 45.w,
              ),
              child: RichText(
                text: TextSpan(children: [
                  TextSpan(
                      text: 'If non of the above work, contact:',
                      style: TextStyle(
                          fontSize: 12.sp, color: FColor.textHint)),
                  TextSpan(
                      text: 'support.followcat.us'.tr,
                      style: TextStyle(
                          fontSize: 12.sp,
                          color: FColor.colorBlue4D5DFA,
                          decoration: TextDecoration.underline),
                      recognizer: recognizer),
                ]),
              ))
        ],
      ),
    );
  }
}
