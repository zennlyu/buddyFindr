import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/page/reset_password/reset_password_logic.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/common/language.dart';

import '../../base_widget/f_image.dart';
import 'package:followcat/data/session_store.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPage();
}

class _ResetPasswordPage extends State<ResetPasswordPage> {
  final ResetPasswordLogic logic = ResetPasswordLogic();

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
              appBar: const FAppBar(
                title: 'Password',
              ),
              body: SingleChildScrollView(
                child: AnimatedBuilder(
                    animation: logic,
                    builder: (context, _) => Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(
                              height: 40,
                            ),
                            Visibility(
                              visible: SessionStore().userInfo.hasPwd ?? false,
                              child: Padding(
                                padding: EdgeInsets.only(left: 50.w),
                                child: Text(
                                  "Original Password",
                                  style: FStyle.getHTS(12,
                                      color: FColor.colorGray808080),
                                ),
                              ),
                            ),

                            Visibility(
                              visible: SessionStore().userInfo.hasPwd ?? false,
                              child: BorderWidget(
                                  margin: EdgeInsets.only(
                                      left: 36.w,
                                      top: 10,
                                      right: 36.w,
                                      bottom: 50.w),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      color: FColor.borderBg),
                                  child: TextFormField(
                                    textAlign: TextAlign.left,
                                    obscureText: logic.eye1.value,
                                    decoration: InputDecoration(
                                        border: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        contentPadding: const EdgeInsets.only(
                                            left: 15, top: 3),
                                        hintText: 'Old Password'.tr,
                                        hintStyle: FStyle.getHTS(
                                          14.sp,
                                        ),
                                        suffixIcon: GestureDetector(
                                            onTap: () {
                                              logic.eye1.value =
                                                  !logic.eye1.value;
                                              logic.update();
                                            },
                                            child: SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: FSvgImage(
                                                'assets/icons_v2.1/pwd_eyes.svg',
                                                color: logic.eye1.value
                                                    ? FColor.color9
                                                    : FColor.textClick,
                                              ),
                                            ))),
                                    style: FStyle.getBTS(14.sp),
                                    onChanged: (v) {
                                      logic.password1.value = v;
                                      logic.update();
                                    },
                                  )),
                            ),
                            // SizedBox(height: 40,),
                            Padding(
                              padding: EdgeInsets.only(left: 50.w),
                              child: Text(
                                "New password",
                                style: FStyle.getHTS(12,
                                    color: FColor.colorGray808080),
                              ),
                            ),
                            BorderWidget(
                                margin: EdgeInsets.only(
                                    left: 36.w,
                                    top: 10,
                                    right: 36.w,
                                    bottom: 10.w),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: FColor.borderBg),
                                child: TextFormField(
                                  textAlign: TextAlign.left,
                                  obscureText: logic.eye2.value,
                                  decoration: InputDecoration(
                                      border: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      contentPadding: const EdgeInsets.only(
                                          left: 15, top: 3),
                                      hintText: 'New Password'.tr,
                                      hintStyle: FStyle.getHTS(
                                        14.sp,
                                      ),
                                      // prefixIcon: Padding(
                                      //     padding: EdgeInsets.symmetric(horizontal: 10)),
                                      suffixIcon: GestureDetector(
                                        onTap: () {
                                          logic.eye2.value = !logic.eye2.value;
                                          logic.update();
                                        },
                                        child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10),
                                            child: SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: FSvgImage(
                                                'assets/icons_v2.1/pwd_eyes.svg',
                                                color: logic.eye2.value
                                                    ? FColor.color9
                                                    : FColor.textClick,
                                              ),
                                            )),
                                      )),
                                  style: FStyle.getBTS(14.sp),
                                  onChanged: (v) {
                                    logic.password2.value = v;
                                    logic.update();
                                  },
                                )),
                            BorderWidget(
                                margin: EdgeInsets.only(
                                    left: 36.w, right: 36.w, bottom: 10.w),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: FColor.borderBg),
                                child: TextFormField(
                                  textAlign: TextAlign.left,
                                  obscureText: logic.eye3.value,
                                  decoration: InputDecoration(
                                      border: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      contentPadding: const EdgeInsets.only(
                                          left: 15, top: 3),
                                      hintText: 'Again New Password'.tr,
                                      hintStyle: FStyle.getHTS(
                                        14.sp,
                                      ),
                                      // prefixIcon: Padding(
                                      //     padding: EdgeInsets.symmetric(horizontal: 10)),
                                      suffixIcon: GestureDetector(
                                        onTap: () {
                                          logic.eye3.value = !logic.eye3.value;
                                          logic.update();
                                        },
                                        child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                            ),
                                            child: SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: FSvgImage(
                                                'assets/icons_v2.1/pwd_eyes.svg',
                                                color: logic.eye3.value
                                                    ? FColor.color9
                                                    : FColor.textClick,
                                              ),
                                            )),
                                      )),
                                  style: FStyle.getBTS(14.sp),
                                  onChanged: (v) {
                                    logic.password3.value = v;
                                    logic.update();
                                  },
                                )),
                            SizedBox(height: 38.w),
                            ButtonWidget(
                              margin: EdgeInsets.only(
                                  left: 36.w, right: 36.w, bottom: 8.w),
                              color: FColor.colorBlue6C8AF4,
                              radius: 30,
                              title: 'OK'.tr,
                              onTap: () {
                                FocusScope.of(context)
                                    .requestFocus(FocusNode());
                                logic.resetPassword();
                              },
                            ),
                          ],
                        )),
              ),
            ));
  }
}
