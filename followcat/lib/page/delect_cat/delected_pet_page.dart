import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';
import 'package:followcat/base_widget/code_confirm_form.dart';

import '../../util/f_route.dart';
import '../../util/websocket_manager.dart';
import 'delected_pet_logic.dart';
import 'package:followcat/data/pet_store.dart';
import '../../base_widget/popup_window.dart';

class DelectedPetBottomSheet {
  static void show(BuildContext context, String petName, String petId) {
    PopupWindow.showSheet(context, (pop) => DelectedPetPage(petName, petId));
  }
}

class DelectedPetPage extends StatefulWidget {
  final String petName;
  final String petId;
  const DelectedPetPage(this.petName, this.petId, {super.key});

  @override
  State<DelectedPetPage> createState() => _DelectedPetPageState();
}

class _DelectedPetPageState extends State<DelectedPetPage> {
  final DelectedPetLogic logic = DelectedPetLogic();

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
        builder: (context, _) => Container(
            margin: const EdgeInsets.symmetric(horizontal: 38),
            width: double.infinity,
            decoration: BoxDecoration(
              color: FColor.white,
              borderRadius: BorderRadius.circular(20),
            ),
            height: 180,
            child: PageView(
              controller: logic.pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [stepPage1(), stepPage2(), stepPage3()],
            )));
  }

  Widget stepPage1() {
    return Container(
        margin: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 20),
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
                const SizedBox(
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
                            style: FStyle.getBTS(12, color: FColor.white),
                          ))),
                )
              ],
            )
          ],
        ));
  }

  Widget stepPage2() {
    return CodeConfirmForm(
      message: "Enter Confirmation Code",
      inputTop: 20,
      margin: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 20),
      controller: logic.textController,
      sendText: logic.sendText,
      canSendCode: () => logic.canSendCode,
      onCodeChanged: (v) => logic.code.value = v,
      onSubmitted: () => logic.removePet(widget.petId),
      onSendCode: () => logic.sendCode(widget.petId),
      onConfirm: () => logic.removePet(widget.petId),
      onCancel: () => logic.popPage(context),
    );
  }

  Widget stepPage3() {
    return Container(
        margin: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text("Removed", style: FStyle.getBTS(18)),
            const SizedBox(
              height: 10,
            ),
            Text("${widget.petName} has been removed from your cat list.?",
                textAlign: TextAlign.center,
                style: FStyle.getBTS(14, color: FColor.colorGray808080)),
            const SizedBox(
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
                      style: FStyle.getBTS(12, color: FColor.white),
                    )))
          ],
        ));
  }
}
