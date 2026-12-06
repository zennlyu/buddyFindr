import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/common/language.dart';
import '../../base_widget/border_widget.dart';
import '../../base_widget/button_widget.dart';
import '../../base_widget/f_appbar.dart';
import '../../base_widget/f_image.dart';
import '../../common/f_color.dart';
import 'login_setpwd_logic.dart';

class CreateAccountSetPwdPage extends StatefulWidget {
  const CreateAccountSetPwdPage({super.key});

  @override
  State<CreateAccountSetPwdPage> createState() =>
      _CreateAccountSetPwdPageState();
}

class _CreateAccountSetPwdPageState extends State<CreateAccountSetPwdPage> {
  final LoginSetPwdLogic logic = LoginSetPwdLogic();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: logic,
      builder: (context, _) => Scaffold(
          backgroundColor: FColor.white,
          appBar: const FAppBar(),
          body: Stack(
            children: [
              SizedBox(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height,
                child: SingleChildScrollView(
                  child: AnimatedBuilder(
                      animation: logic,
                      builder: (context, _) => Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: EdgeInsets.only(left: 20.w),
                                child: Text(
                                  "You’ll need a password",
                                  textAlign: TextAlign.left,
                                  style: FStyle.getBTS(24),
                                ),
                              ),
                              SizedBox(height: 50.w),
                              BorderWidget(
                                  margin: EdgeInsets.only(
                                      left: 20.w, right: 20.w, bottom: 10.w),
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
                                            left: 15, top: 5),
                                        hintText: 'New Password'.tr,
                                        hintStyle: FStyle.getHTS(
                                          14.sp,
                                        ),
                                        suffixIcon: GestureDetector(
                                          onTap: () {
                                            logic.clickEye1();
                                          },
                                          child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10),
                                              child: SizedBox(
                                                width: 20,
                                                height: 20,
                                                child: FSvgImage(
                                                  'assets/icons_v2.1/pwd_eyes.svg',
                                                  color: logic.eye1.value
                                                      ? FColor.color9
                                                      : FColor.textClick,
                                                ),
                                              )),
                                        )),
                                    style: FStyle.getBTS(14.sp),
                                    onChanged: logic.inputPwd1,
                                  )),
                              BorderWidget(
                                  margin: EdgeInsets.only(
                                      left: 20.w, right: 20.w, bottom: 10.w),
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
                                            left: 15, top: 5),
                                        hintText: 'Confirm password'.tr,
                                        hintStyle: FStyle.getHTS(
                                          14.sp,
                                        ),
                                        suffixIcon: GestureDetector(
                                          onTap: () {
                                            logic.clickEye2();
                                          },
                                          child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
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
                                    onChanged: logic.inputPwd2,
                                  )),
                              SizedBox(height: 38.w),
                              ButtonWidget(
                                margin: EdgeInsets.only(
                                    left: 20.w, right: 20.w, bottom: 8.w),
                                radius: 30,
                                color: FColor.colorBlue4D5DFA,
                                title: 'Set',
                                onTap: () {
                                  logic.setPassword();
                                },
                              ),
                            ],
                          )),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 40,
                child: Image.asset(
                  'assets/icons_v2.1/cat_mark_icon.png',
                  width: 45,
                  fit: BoxFit.fitWidth,
                ),
              )
            ],
          )),
    );
  }
}
