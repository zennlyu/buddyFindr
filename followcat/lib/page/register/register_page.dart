import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_pickers.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:followcat/common/language.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'register_logic.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPage();
}

class _RegisterPage extends State<RegisterPage> {
  final RegisterLogic logic = RegisterLogic();
  TapGestureRecognizer recognizerLogin = TapGestureRecognizer();

  @override
  void initState() {
    logic.start();
    recognizerLogin.onTap = () {
      Navigator.of(context).pop();
    };
    super.initState();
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
        bottomNavigationBar: Container(
            height: 80,
            alignment: Alignment.center,
            child: RichText(
              text: TextSpan(children: [
                TextSpan(
                    text: 'Already have an? account '.tr,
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
        body: AnimatedBuilder(
            animation: logic,
            builder: (context, _) => SingleChildScrollView(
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
                            logic.lang.value = r;
                            logic.update();
                          });
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedBuilder(
                                animation: logic,
                                builder: (context, _) => Text(logic.lang.value,
                                    style: FStyle.getHTS(14.sp))),
                            const Icon(Icons.keyboard_arrow_down,
                                size: 15, color: FColor.textHint)
                          ],
                        ),
                      ),
                    ),
                    Container(
                      alignment: Alignment.center,
                      padding: EdgeInsets.only(bottom: 79.w),
                      child: Text('Create your Account',
                          style: FStyle.getBTS(24.sp)),
                    ),
                    Row(
                      children: [
                        Expanded(
                            child: TextButton(
                                onPressed: () {
                                  FocusScope.of(context)
                                      .requestFocus(FocusNode());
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
                                  FocusScope.of(context)
                                      .requestFocus(FocusNode());
                                  logic.selectType(RegisterType.email);
                                },
                                child: Text('EMAIL'.tr,
                                    style: logic.registerType.value ==
                                            RegisterType.email
                                        ? FStyle.getBTS(14.sp)
                                        : FStyle.getHTS(14.sp)))),
                      ],
                    ),
                    if (logic.registerType.value == RegisterType.phone)
                      BorderWidget(
                        child: Row(
                          children: [
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                FPickers.show(
                                    context,
                                    logic.zoneList.value
                                        .map((element) => element.toString())
                                        .toList(),
                                    logic.selectZone.value.zone!, (s) {
                                  logic.changeZone(logic.zoneList.value
                                      .firstWhere((element) =>
                                          element.toString() == s));
                                });
                              },
                              child: Container(
                                width: 77.w,
                                alignment: Alignment.center,
                                child: Text(logic.selectZone.value.toString(),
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
                                  hintStyle: FStyle.getHTS(
                                    16.sp,
                                  ),
                                  focusedBorder: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  contentPadding: const EdgeInsets.all(0),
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
                    if (logic.registerType.value == RegisterType.email)
                      BorderWidget(
                        child: TextFormField(
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                              border: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              hintStyle: FStyle.getHTS(
                                16.sp,
                              ),
                              hintText: 'Email Account'.tr,
                              contentPadding: const EdgeInsets.all(0),
                              isCollapsed: true),
                          style: FStyle.getBTS(14.sp),
                          controller: logic.controllerEmail,
                          onChanged: logic.input,
                        ),
                      ),
                    Container(
                      padding: EdgeInsets.only(top: 14.w, bottom: 117.w),
                      alignment: Alignment.center,
                      child: Text(
                        'you may receive SMS updates from followcat \nand can opt out at any time.'
                            .tr,
                        style:
                            TextStyle(fontSize: 12.sp, color: FColor.textHint),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    //Expanded(child: SizedBox()),
                    ButtonWidget(
                      title: 'SIGN UP'.tr,
                      onTap: () {
                        FocusScope.of(context).requestFocus(FocusNode());
                        logic.sign();
                      },
                    ),
                  ],
                ))),
      ),
    );
  }
}
