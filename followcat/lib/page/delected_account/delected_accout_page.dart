import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';
import 'package:followcat/base_widget/code_confirm_form.dart';

import '../../data/auth_controller.dart';
import 'delected_accout_logic.dart';
import '../../base_widget/popup_window.dart';

class DelectedAccountBottomSheet {
  static void show(BuildContext context) {
    PopupWindow.showSheet(context, (pop) => const DelectedAccountPage());
  }
}

class DelectedAccountPage extends StatefulWidget {
  const DelectedAccountPage({super.key});

  @override
  State<DelectedAccountPage> createState() => _DelectedAccountPageState();
}

class _DelectedAccountPageState extends State<DelectedAccountPage> {
  final DelectedAccountLogic logic = DelectedAccountLogic();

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
    return Container(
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
        ));
  }

  Widget stepPage1() {
    return Container(
        margin: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text("Delete Account?", style: FStyle.getBTS(18)),
            Text(
                "your cat information will be removed permanently, are you sure?",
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
                          child: Text("Yes", style: FStyle.getBTS(12)),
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
                            "No",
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
      message: "We’ve sent a confirmation code to your email, please enter it",
      controller: logic.textController,
      sendText: logic.sendText,
      canSendCode: () => logic.canSendCode,
      onCodeChanged: (v) => logic.code.value = v,
      onSubmitted: logic.accountCancellation,
      onSendCode: logic.sendCode,
      onConfirm: logic.accountCancellation,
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
            Text("Delete Account?", style: FStyle.getBTS(18)),
            const SizedBox(
              height: 10,
            ),
            Text("Thanks for your presious time. You’re welcome to come back?",
                textAlign: TextAlign.center,
                style: FStyle.getBTS(14, color: FColor.colorGray808080)),
            const SizedBox(
              height: 10,
            ),
            ButtonWidget(
                onTap: () {
                  logic.popPage(context);
                  AuthController().logout();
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
