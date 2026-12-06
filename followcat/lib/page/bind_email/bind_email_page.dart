import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/compat/getx_shim.dart';

import 'bind_email_logic.dart';

class BindEmailPage extends StatefulWidget {
  const BindEmailPage({super.key});

  @override
  State<BindEmailPage> createState() => _BindEmailPage();
}

class _BindEmailPage extends State<BindEmailPage> {
  final BindEmailLogic logic = BindEmailLogic();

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
              appBar: FAppBar(
                title: 'Bind email'.tr,
              ),
              body: Column(
                children: [
                  const Expanded(child: SizedBox()),
                  BorderWidget(
                    margin:
                        EdgeInsets.only(left: 36.w, right: 36.w, bottom: 18.w),
                    child: TextFormField(
                        textAlign: TextAlign.center,
                        initialValue: logic.email.value,
                        decoration: InputDecoration(
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.only(left: 10),
                            isCollapsed: true,
                            hintText: 'email'.tr,
                            hintStyle: FStyle.getHTS(
                              14.sp,
                            )),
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
                          logic.sendCode();
                        },
                        child: Container(
                          padding: EdgeInsets.only(left: 20,right: 10),
                          width: 60,
                          alignment: Alignment.center,
                          child: Text(logic.sendText.value,style: FStyle.getBTS(14.sp)),
                        ),
                      )
                    ],
                  ),*/
                  const Expanded(child: SizedBox()),
                  ButtonWidget(
                    radius: 31.w,
                    height: 65.w,
                    margin: EdgeInsets.symmetric(horizontal: 26.w),
                    title: 'Go'.tr,
                    onTap: () {
                      logic.bind();
                    },
                  ),
                  const SizedBox(height: 50)
                ],
              ),
            ));
  }
}
