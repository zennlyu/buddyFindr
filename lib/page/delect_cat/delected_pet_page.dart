import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:kumi_popup_window/kumi_popup_window.dart';

import '../../base_widget/border_widget.dart';
import '../../util/f_route.dart';
import '../../util/websocket_manager.dart';
import 'delected_pet_logic.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/pet_store.dart';

class DelectedPetBottomSheet {
  static void show(BuildContext context, String petName, String petId) {
    showPopupWindow(
      context,
      gravity: KumiPopupGravity.center,
      bgColor: Colors.grey.withValues(alpha: 0.5),
      clickOutDismiss: false,
      clickBackDismiss: false,
      customAnimation: false,
      customPop: false,
      customPage: false,
      underStatusBar: false,
      underAppBar: true,
      // offsetX: 0,
      // offsetY: 0,
      childSize: Size(0, 0),
      duration: Duration(milliseconds: 200),
      onShowStart: (pop) {
        AppLog.d("showStart");
      },
      onShowFinish: (pop) {
        AppLog.d("showFinish");
      },
      onDismissStart: (pop) {
        AppLog.d("dismissStart");
      },
      onDismissFinish: (pop) {
        AppLog.d("dismissFinish");
      },
      onClickOut: (pop) {
        AppLog.d("onClickOut");
      },
      onClickBack: (pop) {
        AppLog.d("onClickBack");
      },
      childFun: (pop) {
        return DelectedPetPage(petName, petId);
      },
    );
  }
}

class DelectedPetPage extends StatefulWidget {
  final String petName;
  final String petId;
  DelectedPetPage(this.petName, this.petId, {Key? key}) : super(key: key);

  @override
  State<DelectedPetPage> createState() => _DelectedPetPageState();
}

class _DelectedPetPageState extends State<DelectedPetPage> {
  final logic = Get.put(DelectedPetLogic());

  @override
  Widget build(BuildContext context) {
    return Obx(() => Container(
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
          children: [stepPage1(), stepPage2(), stepPage3()],
        )));
  }

  Widget stepPage1() {
    return Container(
        margin: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text("Delete ${widget.petName}?", style: FStyle.getBTS(18)),
            Text(
                "your cat (and the collar associated with it) information will be removed permanently, are you sure?",
                textAlign: TextAlign.center,
                style: FStyle.getBTS(14, color: FColor.colorGray808080)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                    child: ButtonWidget(
                        onTap: () {
                          logic.nextPage(1);
                        },
                        radius: 30,
                        margin: EdgeInsets.zero,
                        color: FColor.colorBlueE9ECFF,
                        showShadow: false,
                        child: Container(
                          alignment: Alignment.center,
                          height: 30,
                          child: Text("Remove",
                              style: FStyle.getBTS(12, color: Colors.red)),
                        ))),
                SizedBox(
                  width: 20,
                ),
                Expanded(
                  child: ButtonWidget(
                      onTap: () {
                        logic.popPage(context);
                      },
                      radius: 30,
                      margin: EdgeInsets.zero,
                      color: FColor.colorBlue6C8AF4,
                      child: Container(
                          alignment: Alignment.center,
                          height: 30,
                          child: Text(
                            "Keep",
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
        margin: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text("Enter Confirmation Code",
                textAlign: TextAlign.center,
                style: FStyle.getBTS(14, color: FColor.colorGray808080)),
            Container(
                height: 40,
                margin: EdgeInsets.only(top: 20),
                child: BorderWidget(
                    margin: EdgeInsets.only(left: 20.w, right: 20.w),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: FColor.colorGrayF2F2F2),
                    child: Row(
                      children: [
                        Expanded(
                            child: TextField(
                          keyboardType: TextInputType.number,
                          onSubmitted: (v) {
                            logic.removePet(widget.petId);
                          },
                          onChanged: (v) {
                            logic.code.value = v;
                          },
                          controller: logic.textController,
                          textAlign: TextAlign.left,
                          style: FStyle.getBTS(14.sp),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            contentPadding:
                                EdgeInsets.only(bottom: 10, left: 15),
                            hintStyle: FStyle.getHTS(14.sp),
                            hintText: 'Code',
                          ),
                        )),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            logic.sendCode(widget.petId);
                          },
                          child: Container(
                            padding: EdgeInsets.only(left: 20, right: 10),
                            width: 70,
                            alignment: Alignment.center,
                            child: Text(logic.sendText.value,
                                style: FStyle.getBTS(14.sp,
                                    color: logic.sendText.value == "Send"
                                        ? FColor.colorBlue4D5DFA
                                        : FColor.colorGrayB2B2B2)),
                          ),
                        )
                      ],
                    ))),
            SizedBox(
              height: 15,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                    child: ButtonWidget(
                        onTap: () {
                          logic.removePet(widget.petId);
                        },
                        radius: 30,
                        margin: EdgeInsets.zero,
                        color: FColor.colorBlueE9ECFF,
                        showShadow: false,
                        child: Container(
                          alignment: Alignment.center,
                          height: 30,
                          child: Text("Remove",
                              style: FStyle.getBTS(12, color: Colors.red)),
                        ))),
                SizedBox(
                  width: 20,
                ),
                Expanded(
                  child: ButtonWidget(
                      onTap: () {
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
                          ))),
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
            Text("Removed", style: FStyle.getBTS(18)),
            SizedBox(
              height: 10,
            ),
            Text("${widget.petName} has been removed from your cat list.?",
                textAlign: TextAlign.center,
                style: FStyle.getBTS(14, color: FColor.colorGray808080)),
            SizedBox(
              height: 20,
            ),
            ButtonWidget(
                onTap: () async {
                  PetStore()
                      .petInfoList
                      .removeWhere((element) => element.petId == widget.petId);
                  PetStore().setDefaultPetInfo(PetStore().petInfoList.first);
                  WebSocketManager()
                      .switchPet(PetStore().petInfoList.first.petId ?? '');
                  FRoute.offAll(FRoute.home);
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
                    )))
          ],
        ));
  }
}
