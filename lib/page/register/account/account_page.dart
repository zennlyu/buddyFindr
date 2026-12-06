import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../base_widget/f_image.dart';
import 'account_logic.dart';

//入参 isNew true 代表注册 false 代表重置密码
class AccountPage extends StatelessWidget {
  final logic = Get.put(AccountLogic());

  AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AccountLogic>(
        init: AccountLogic(),
        builder: (ctrl) => Scaffold(
              body: SingleChildScrollView(
                child: Obx(() => Column(
                      children: [
                        Container(
                          alignment: Alignment.center,
                          padding: EdgeInsets.only(bottom: 54.w, top: 128.w),
                          child: Text(
                              ctrl.isNew.value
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
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 10)),
                                suffixIcon: const Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 10))),
                            style: FStyle.getBTS(14.sp),
                            onChanged: logic.inputAccount,
                          ),
                        ),
                        SizedBox(height: 10.w),
                        BorderWidget(
                          child: TextFormField(
                            textAlign: TextAlign.center,
                            obscureText: ctrl.eye.value,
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
                                  ctrl.clickEye();
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: FSvgImage(
                                      'assets/icons_v2.1/pwd_eyes.svg',
                                      color: ctrl.eye.value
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
                            FocusScope.of(context).requestFocus(FocusNode());
                            ctrl.next();
                          },
                        ),
                      ],
                    )),
              ),
            ));
  }
}
