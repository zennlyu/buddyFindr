import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';
import 'package:followcat/common/language.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../base_widget/f_image.dart';
import 'account_logic.dart';

//入参 isNew true 代表注册 false 代表重置密码
class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final AccountLogic logic = AccountLogic();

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
              body: SingleChildScrollView(
                child: AnimatedBuilder(
                    animation: logic,
                    builder: (context, _) => Column(
                          children: [
                            Container(
                              alignment: Alignment.center,
                              padding:
                                  EdgeInsets.only(bottom: 54.w, top: 128.w),
                              child: Text(
                                  logic.isNew.value
                                      ? 'Add your ID and Password'.tr
                                      : 'Reset Password'.tr,
                                  style: FStyle.getBTS(24.sp)),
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
                                    hintText: 'ID'.tr,
                                    prefixIcon: const Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 10)),
                                    suffixIcon: const Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 10))),
                                style: FStyle.getBTS(14.sp),
                                onChanged: logic.inputAccount,
                              ),
                            ),
                            SizedBox(height: 10.w),
                            BorderWidget(
                              child: TextFormField(
                                textAlign: TextAlign.center,
                                obscureText: logic.eye.value,
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  hintStyle: FStyle.getHTS(
                                    16.sp,
                                  ),
                                  hintText: 'Password'.tr,
                                  prefixIcon: const Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 10)),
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
                                  ),
                                ),
                                style: FStyle.getBTS(14.sp),
                                onChanged: logic.inputPassword,
                              ),
                            ),
                            SizedBox(height: 109.w),
                            ButtonWidget(
                              title: 'NEXT'.tr,
                              onTap: () {
                                FocusScope.of(context)
                                    .requestFocus(FocusNode());
                                logic.next();
                              },
                            ),
                          ],
                        )),
              ),
            ));
  }
}
