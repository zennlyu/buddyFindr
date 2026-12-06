import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/common/language.dart';

import '../../base_widget/f_image.dart';
import 'forgot_password_logic.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPage();
}

class _ForgotPasswordPage extends State<ForgotPasswordPage> {
  final ForgotPasswordLogic logic = ForgotPasswordLogic();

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
        appBar: FAppBar(title: 'Set Password'.tr),
        body: SingleChildScrollView(
          child: AnimatedBuilder(
              animation: logic,
              builder: (context, _) => Column(
                    children: [
                      SizedBox(height: 50.w),
                      BorderWidget(
                        margin: EdgeInsets.only(
                            left: 36.w, right: 36.w, bottom: 10.w),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: FColor.borderBg),
                        child: TextFormField(
                          textAlign: TextAlign.left,
                          decoration: InputDecoration(
                              border: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.only(left: 15),
                              hintText: 'Email'.tr,
                              hintStyle: FStyle.getHTS(
                                14.sp,
                              ),
                              isCollapsed: true),
                          style: FStyle.getBTS(14.sp),
                          onChanged: logic.inputAccount,
                        ),
                      ),
                      BorderWidget(
                          margin: EdgeInsets.only(
                              left: 36.w, right: 36.w, bottom: 10.w),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: FColor.borderBg),
                          child: TextFormField(
                            textAlign: TextAlign.left,
                            obscureText: logic.eye.value,
                            decoration: InputDecoration(
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                contentPadding:
                                    const EdgeInsets.only(left: 15, top: 5),
                                hintText: 'New Password'.tr,
                                hintStyle: FStyle.getHTS(
                                  14.sp,
                                ),
                                suffixIcon: GestureDetector(
                                  onTap: () {
                                    logic.clickEye();
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10),
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: FSvgImage(
                                        'assets/icons_v2.1/pwd_eyes.svg',
                                        color: logic.eye.value
                                            ? FColor.color9
                                            : FColor.textClick,
                                      ),
                                    ),
                                  ),
                                )),
                            style: FStyle.getBTS(14.sp),
                            onChanged: logic.inputPassword,
                          )),
                      BorderWidget(
                        margin: EdgeInsets.only(
                            left: 36.w, right: 36.w, bottom: 10.w),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: FColor.borderBg),
                        child: Row(
                          children: [
                            Expanded(
                                child: TextFormField(
                              textAlign: TextAlign.left,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                contentPadding:
                                    const EdgeInsets.only(left: 15, bottom: 13),
                                hintText: 'Verification code'.tr,
                                hintStyle: FStyle.getHTS(
                                  14.sp,
                                ),
                                // prefixIcon: Padding(
                                //     padding: EdgeInsets.symmetric(horizontal: 3)),
                              ),
                              style: FStyle.getBTS(14.sp),
                              onChanged: logic.inputCode,
                            )),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                logic.sendCode();
                              },
                              child: Container(
                                padding:
                                    const EdgeInsets.only(left: 20, right: 10),
                                width: 80,
                                // alignment: Alignment.center,
                                child: Text(logic.sendText.value,
                                    textAlign: TextAlign.right,
                                    style: FStyle.getBTS(14.sp,
                                        color: logic.sendText.value == "Send"
                                            ? FColor.colorBlue4D5DFA
                                            : FColor.colorGrayB2B2B2)),
                              ),
                            )
                          ],
                        ),
                      ),
                      SizedBox(height: 38.w),
                      ButtonWidget(
                        margin: EdgeInsets.only(
                            left: 36.w, right: 36.w, bottom: 8.w),
                        radius: 30,
                        color: FColor.colorBlue4D5DFA,
                        title: 'OK'.tr,
                        onTap: () {
                          logic.forgotPassword();
                        },
                      ),
                    ],
                  )),
        ),
      ),
    );
  }
}
