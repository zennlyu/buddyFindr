import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'bind_email_logic.dart';

class BindEmailPage extends StatefulWidget {
  @override
  _BindEmailPage createState() => _BindEmailPage();
}

class _BindEmailPage extends State<BindEmailPage> {
  final logic = Get.put(BindEmailLogic());

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BindEmailLogic>(
        init: BindEmailLogic(),
        builder: (ctrl) => Scaffold(
              appBar: FAppBar(
                title: 'Bind email'.tr,
              ),

              body: Column(
                children: [
                  Expanded(child: SizedBox()),
                  BorderWidget(
                    margin:
                        EdgeInsets.only(left: 36.w, right: 36.w, bottom: 18.w),
                    child: TextFormField(
                        textAlign: TextAlign.center,
                        initialValue: ctrl.email.value,
                        decoration: InputDecoration(
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.only(left: 10),
                            isCollapsed: true,
                            hintText: 'email'.tr,
                            hintStyle: FStyle.getHTS(14.sp,)),
                        style: FStyle.getBTS(14.sp),
                        onChanged: logic.inputEmail),

                  ),
                  /*Row(
                    children: [
                      Expanded(child: TextFormField(
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          contentPadding: EdgeInsets.only(left: 10),
                          hintText: 'Verification code'.tr,
                          hintStyle: FStyle.getHTS(14.sp,fontFamily:FStyle.fontFamily),
                          prefixIcon: Padding(padding: EdgeInsets.symmetric(horizontal: 10)),
                        ),
                        style: FStyle.getBTS(14.sp),
                        onChanged: logic.inputCode,
                      )),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: (){
                          ctrl.sendCode();
                        },
                        child: Container(
                          padding: EdgeInsets.only(left: 20,right: 10),
                          width: 60,
                          alignment: Alignment.center,
                          child: Text(ctrl.sendText.value,style: FStyle.getBTS(14.sp)),
                        ),
                      )
                    ],
                  ),*/
                  Expanded(child: SizedBox()),
                  ButtonWidget(
                    radius: 31.w,
                    height: 65.w,
                    margin: EdgeInsets.symmetric(horizontal: 26.w),
                    title: 'Go'.tr,
                    onTap: () {
                      ctrl.bind();
                    },
                  ),
                  SizedBox(height: 50)
                ],
              ),
            ));
  }

  void _goTo(BindEmailLogic ctrl) async {
    if (FUtil.isEmptyList(UserData().petInfoList)) {
      FRoute.push(FRoute.catRegister);
    } else {

      FRoute.push(FRoute.home);
    }
  }
}
