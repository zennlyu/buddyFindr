import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/base_widget/f_pickers.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'register_logic.dart';

class RegisterPage extends StatefulWidget {
  @override
  _RegisterPage createState() => new _RegisterPage();
}

class _RegisterPage extends State<RegisterPage> {
  final logic = Get.put(RegisterLogic());
  TapGestureRecognizer recognizerLogin = TapGestureRecognizer();

  @override
  void initState() {
    recognizerLogin.onTap = () {
      Get.back();
    };
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RegisterLogic>(
      init: RegisterLogic(),
      builder: (ctrl) => Scaffold(
        bottomNavigationBar: Container(
            height: 80,
            alignment: Alignment.center,
            child: RichText(
              text: TextSpan(children: [
                TextSpan(
                    text: 'Already have an account? '.tr,
                    style: TextStyle(fontSize: 12.sp, color: FColor.textHint)),
                TextSpan(
                    text: 'Log in.'.tr,
                    style: TextStyle(
                        fontSize: 12.sp,
                        color: FColor.primeColor,
                        decoration: TextDecoration.underline),

                    recognizer: recognizerLogin),
              ]),
            )),
        body: Obx(() => SingleChildScrollView(
                child: Column(
              children: [
                Container(
                  padding: EdgeInsets.only(
                      top: MediaQuery.of(context).padding.top + 10,
                      bottom: 78.w),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      FPickers.showLanguage(context, onResult: (r) {

                        ctrl.lang.value = r;
                        ctrl.update();
                      });
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Obx(() =>
                            Text(ctrl.lang.value, style: FStyle.getHTS(14.sp))),
                        Icon(Icons.keyboard_arrow_down,
                            size: 15, color: FColor.textHint)

                      ],
                    ),
                  ),
                ),
                Container(
                  alignment: Alignment.center,
                  padding: EdgeInsets.only(bottom: 79.w),
                  child:
                      Text('Create your Account', style: FStyle.getBTS(24.sp)),

                ),
                Row(
                  children: [
                    Expanded(
                        child: TextButton(
                            onPressed: () {
                              FocusScope.of(context).requestFocus(FocusNode());
                              logic.selectType(RegisterType.phone);
                            },
                            child: Text('PHONE'.tr,
                                style: logic.registerType.value ==
                                        RegisterType.phone

                                    ? FStyle.getBTS(14.sp)
                                    : FStyle.getHTS(14.sp)))),
                    Expanded(
                        child: TextButton(
                            onPressed: () {

                              FocusScope.of(context).requestFocus(FocusNode());
                              logic.selectType(RegisterType.email);
                            },
                            child: Text('EMAIL'.tr,
                                style: logic.registerType.value ==
                                        RegisterType.email

                                    ? FStyle.getBTS(14.sp)
                                    : FStyle.getHTS(14.sp)))),
                  ],
                ),
                if (ctrl.registerType.value == RegisterType.phone)
                  BorderWidget(
                    child: Row(
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            FPickers.show(
                                context,
                                ctrl.zoneList
                                    .map((element) => element.toString())
                                    .toList(),
                                ctrl.selectZone.value.zone, (s) {
                              ctrl.changeZone(ctrl.zoneList.firstWhere(
                                  (element) => element.toString() == s));
                            });
                          },
                          child: Container(
                            width: 77.w,
                            alignment: Alignment.center,
                            child: Text('${ctrl.selectZone.value.toString()}',
                                style: FStyle.getHTS(16.sp)),
                          ),
                        ),
                        Container(
                          width: 1.w,
                          color: FColor.textHint,
                          margin: EdgeInsets.only(top: 10.w, bottom: 10.w),
                        ),
                        Expanded(
                            child: TextFormField(
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Phone Number'.tr,
                              hintStyle: FStyle.getHTS(16.sp,),
                              focusedBorder: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              contentPadding: EdgeInsets.all(0),
                              isCollapsed: true),
                          style: FStyle.getBTS(14.sp),
                          controller: logic.controller,
                          onChanged: logic.input,
                        )),
                        SizedBox(
                          width: 78.w,
                        )
                      ],
                    ),
                  ),
                if (ctrl.registerType.value == RegisterType.email)

                  BorderWidget(
                    child: TextFormField(
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          hintStyle: FStyle.getHTS(16.sp,),
                          hintText: 'Email Account'.tr,
                          contentPadding: EdgeInsets.all(0),
                          isCollapsed: true),
                      style: FStyle.getBTS(14.sp),
                      controller: ctrl.controllerEmail,
                      onChanged: logic.input,
                    ),
                  ),
                Container(
                  padding: EdgeInsets.only(top: 14.w, bottom: 117.w),
                  alignment: Alignment.center,
                  child: Text(
                    'you may receive SMS updates from followcat \nand can opt out at any time.'
                        .tr,

                    style: TextStyle(fontSize: 12.sp, color: FColor.textHint),
                    textAlign: TextAlign.center,
                  ),
                ),
                //Expanded(child: SizedBox()),
                ButtonWidget(
                  title: 'SIGN UP'.tr,
                  onTap: () {
                    FocusScope.of(context).requestFocus(FocusNode());
                    ctrl.sign();
                  },
                ),
              ],
            ))),
      ),
    );
  }
}
