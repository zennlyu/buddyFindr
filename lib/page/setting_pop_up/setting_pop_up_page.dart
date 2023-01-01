import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:kumi_popup_window/kumi_popup_window.dart';

import '../../base_widget/border_widget.dart';
import '../../data/user_data.dart';
import '../../main.dart';
import '../../util/event_bus_action.dart';
import 'setting_pop_up_logic.dart';
import '../../network/composer/f_composer.dart';
import '../../network/composer/f_request_callback.dart';
import '../../network/service/f_service.dart';

class DetachCollarBottomSheet {
  static void show(BuildContext context, String cId){
    showPopupWindow(
      context,
      gravity: KumiPopupGravity.center,
      bgColor: Colors.grey.withOpacity(0.5),
      clickOutDismiss: false,
      clickBackDismiss: false,
      customAnimation: false,
      customPop: false,
      customPage: false,
      underStatusBar: false,
      underAppBar: true,
      // offsetX: 0,
      // offsetY: 0,
      childSize:Size(0,0),
      duration: Duration(milliseconds: 200),
      onShowStart: (pop) {
        print("showStart");
      },
      onShowFinish: (pop) {
        print("showFinish");
      },
      onDismissStart: (pop) {
        print("dismissStart");
      },
      onDismissFinish: (pop) {
        print("dismissFinish");
      },
      onClickOut: (pop) {
        print("onClickOut");
      },
      onClickBack: (pop) {
        print("onClickBack");
      },
      childFun: (pop) {
        return DetachCollarPage(cId);
      },
    );
  }
}

class DetachCollarPage extends StatefulWidget {
  final String cId;

  DetachCollarPage(
      this.cId
  );

  @override
  State<DetachCollarPage> createState() => _DetachCollarPageState();
}

class _DetachCollarPageState extends State<DetachCollarPage> {
  final logic = Get.put(DetachCollarLogic());
  String collarId;

  @override
  void initState() {
    collarId = widget.cId;
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: const EdgeInsets.symmetric(horizontal: 38),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        height: 180,
        child: PageView(
          controller: logic.pageController,
          physics: NeverScrollableScrollPhysics(),
          children: [stepPage1(),stepPage2(),stepPage3()],
        ));
  }

  Widget stepPage1() {
    return Container(
        margin: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text("Reset Collar?", style: FStyle.getBTS(18)),
            Text(
                "your device will be reset",
                textAlign: TextAlign.center,
                style: FStyle.getBTS(14,color: FColor.colorGray808080)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                    child: ButtonWidget(
                        onTap: (){
                          logic.nextPage(1);
                        },
                        radius: 30,
                        margin: EdgeInsets.zero,
                        color: FColor.colorBlueE9ECFF,
                        showShadow:false,
                        child: Container(
                          alignment: Alignment.center,
                          height: 30,
                          child: Text("Yes", style: FStyle.getBTS(12)),
                        ))),
                SizedBox(
                  width: 20,
                ),
                Expanded(
                  child: ButtonWidget(
                      onTap: (){
                        logic.popPage(context);
                      },
                      radius: 30,
                      margin: EdgeInsets.zero,
                      color: FColor.colorBlue6C8AF4,
                      child: Container(
                          alignment: Alignment.center,
                          height: 30,
                          child: Text(
                            "No",
                            style: FStyle.getBTS(12, color: Colors.white),
                          ))),
                )
              ],
            )
          ],
        ));
  }

  Widget stepPage2() {
    return Container(
        margin: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
                "We’ve sent a confirmation code to your email, please enter it",
                textAlign: TextAlign.center,
                style: FStyle.getBTS(14, color: FColor.colorGray808080)),
            Container(
                height: 40,
                margin: EdgeInsets.only(top: 15),
                child: BorderWidget(
                    margin: EdgeInsets.only(left: 20.w, right: 20.w),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: FColor.colorGrayF2F2F2
                    ),
                    child: Row(
                      children: [
                        Expanded(
                            child:  TextField(
                          keyboardType: TextInputType.number,
                          onSubmitted: (v){
                            logic.detachDevice(collarId);
                          },
                          onChanged: (v) {
                            logic.code.value =v;
                          },
                          // controller: TextEditingController(),
                          controller: logic.textController,
                          textAlign: TextAlign.left,
                          style: FStyle.getBTS(14.sp),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.only(bottom: 10, left: 15),
                            hintStyle:
                            FStyle.getHTS(14.sp),
                            hintText: 'Code',
                          ),
                        ) ),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            logic.sendCode();
                          },
                          child: Container(
                            padding: EdgeInsets.only(left: 20, right: 10),
                            width: 70,
                            alignment: Alignment.center,
                            child: Text(
                                logic.sendText.value,
                                style: FStyle.getBTS(
                                    14.sp,
                                    color: logic.sendText.value == "Send"
                                    ? FColor.colorBlue4D5DFA
                                    : FColor.colorGrayB2B2B2
                                )
                            ),
                          ),
                        )
                      ],
                    )
                )),
            SizedBox(height: 15,),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                    child: ButtonWidget(
                        onTap: () async {
                          // logic.accountCancellation();
                          logic.resetCollar(collarId);
                          Get.back();
                          Get.back();
                        },
                        radius: 30,
                        margin: EdgeInsets.zero,
                        color: FColor.colorBlueE9ECFF,
                        showShadow:false,
                        child: Container(
                          alignment: Alignment.center,
                          height: 30,
                          child: Text("Remove", style: FStyle.getBTS(12,color: Colors.red)),
                        ))),
                SizedBox(
                  width: 20,
                ),
                Expanded(
                  child: ButtonWidget(
                      onTap: (){
                        logic.popPage(context);
                      },
                      radius: 30,
                      margin: EdgeInsets.zero,
                      color: FColor.colorBlue6C8AF4,
                      child: Container(
                          alignment: Alignment.center,
                          height: 30,
                          child: Text(
                            "Back",
                            style: FStyle.getBTS(12, color: Colors.white),
                          )
                      )
                  ),
                )
              ],
            )
          ],
        ));
  }

  Widget stepPage3() {
    return Container(
        margin: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text("Delete Account?", style: FStyle.getBTS(18)),
            SizedBox(height: 10,),
            Text(
                "Thanks for your presious time. You’re welcome to come back?",
                textAlign: TextAlign.center,
                style: FStyle.getBTS(14,color: FColor.colorGray808080)),
            SizedBox(height: 10,),
            ButtonWidget(
                onTap: (){
                  logic.popPage(context);
                  UserData().logout();
                },
                radius: 30,
                margin: EdgeInsets.zero,
                color: FColor.colorBlue6C8AF4,
                child: Container(
                    alignment: Alignment.center,
                    height: 30,
                    child: Text(
                      "OK",
                      style: FStyle.getBTS(12, color: Colors.white),
                    )
                )
            )
          ],
        ));
  }
}