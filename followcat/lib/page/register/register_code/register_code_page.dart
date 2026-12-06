import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/util/f_util.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:followcat/common/language.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'register_code_logic.dart';

class RegisterCodePage extends StatefulWidget {
  const RegisterCodePage({super.key});

  @override
  State<RegisterCodePage> createState() => _RegisterCodePage();
}

class _RegisterCodePage extends State<RegisterCodePage> {
  TapGestureRecognizer recognizerLogin = TapGestureRecognizer();
  final RegisterCodeLogic logic = RegisterCodeLogic();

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
                          style: TextStyle(
                              fontSize: 12.sp, color: FColor.textHint)),
                      TextSpan(
                          text: 'Log in.'.tr,
                          style: TextStyle(
                              fontSize: 12.sp,
                              color: FColor.primeColor,
                              decoration: TextDecoration.underline),
                          recognizer: recognizerLogin),
                    ]),
                  )),
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                      alignment: Alignment.center,
                      padding: EdgeInsets.only(bottom: 54.w, top: 128.w),
                      child: Text('Create your Account'.tr,
                          style: FStyle.getBTS(24.sp)),
                    ),
                    Container(
                      alignment: Alignment.center,
                      margin: EdgeInsets.only(bottom: 10.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                              onPressed: () {
                                Navigator.of(context).pop(true);
                              },
                              child: Text(
                                FUtil.isNotEmptyString(logic.phone.value)
                                    ? 'Change the Email Address'.tr
                                    : 'Change the phone number'.tr,
                                style: FStyle.getBTS(14.sp,
                                    color: FColor.textClick),
                              )),
                          Text(
                            'or'.tr,
                            style: FStyle.getHTS(14.sp),
                          ),
                          TextButton(
                              onPressed: () {
                                logic.send();
                              },
                              child: Text(
                                'Resend Code'.tr,
                                style: FStyle.getBTS(14.sp,
                                    color: FColor.textClick),
                              )),
                        ],
                      ),
                    ),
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
                            hintText: 'Confirmation code'.tr,
                            contentPadding: const EdgeInsets.all(0),
                            isCollapsed: true),
                        style: FStyle.getBTS(14.sp),
                        onChanged: logic.input,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.only(top: 14.w, bottom: 20.w),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('We’ve send a confirmation code to'.tr,
                              style: FStyle.getHTS(12.sp)),
                          Text(
                              FUtil.isEmptyString(logic.phone.value)
                                  ? logic.email.value
                                  : '${logic.zoneInfo.value.zone}  ${logic.phone.value}',
                              style: FStyle.getHTS(12.sp,
                                  decoration: TextDecoration.underline))
                        ],
                      ),
                    ),
                    ButtonWidget(
                      title: 'Next'.tr,
                      onTap: () {
                        FocusScope.of(context).requestFocus(FocusNode());
                        logic.next();
                      },
                    ),
                  ],
                ),
              ),
            ));
  }
}
