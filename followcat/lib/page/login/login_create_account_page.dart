import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/common/language.dart';
import '../../base_widget/border_widget.dart';
import '../../base_widget/button_widget.dart';
import '../../base_widget/f_appbar.dart';
import '../../common/f_color.dart';
import 'login_create_account_logic.dart';

class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  final CreateAccountLogic logic = CreateAccountLogic();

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
                                  "Create your account",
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
                                  decoration: InputDecoration(
                                      border: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.only(left: 15),
                                      hintText: 'ID'.tr,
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
                                    left: 20.w, right: 20.w, bottom: 10.w),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: FColor.borderBg),
                                child: TextFormField(
                                  textAlign: TextAlign.left,
                                  decoration: InputDecoration(
                                      border: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.only(left: 15),
                                      hintText: 'Email'.tr,
                                      hintStyle: FStyle.getHTS(
                                        14.sp,
                                      ),
                                      isCollapsed: true),
                                  style: FStyle.getBTS(14.sp),
                                  onChanged: logic.inputEmail,
                                ),
                              ),
                              BorderWidget(
                                margin: EdgeInsets.only(
                                    left: 20.w, right: 20.w, bottom: 10.w),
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
                                        contentPadding: const EdgeInsets.only(
                                            left: 15, bottom: 13),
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
                                        logic.checkID();
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.only(
                                            left: 20, right: 10),
                                        width: 80,
                                        // alignment: Alignment.center,
                                        child: Text(logic.sendText.value,
                                            textAlign: TextAlign.right,
                                            style: FStyle.getBTS(14.sp,
                                                color: logic.sendText.value ==
                                                        "Send"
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
                                    left: 20.w, right: 20.w, bottom: 8.w),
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
