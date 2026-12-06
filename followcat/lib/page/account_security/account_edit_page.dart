import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/common/language.dart';
import '../../base_widget/border_widget.dart';
import '../../base_widget/button_widget.dart';
import '../../base_widget/f_appbar.dart';
import '../../base_widget/f_image.dart';
import '../../base_widget/f_pickers.dart';
import '../../common/f_color.dart';
import 'account_edit_logic.dart';

class AccountEditPage extends StatefulWidget {
  const AccountEditPage({super.key});

  @override
  State<AccountEditPage> createState() => _AccountEditPageState();
}

class _AccountEditPageState extends State<AccountEditPage> {
  final AccountEditPageLogic logic = AccountEditPageLogic();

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
        builder: (context, _) => AnimatedBuilder(
            animation: logic,
            builder: (context, _) => Scaffold(
                backgroundColor: FColor.white,
                appBar: FAppBar(
                  title: logic.navTitle.value,
                  // actions: [
                  //   GestureDetector(
                  //       onTap: () {
                  //         logic.saveEvent(context);
                  //       },
                  //       child: Container(
                  //         alignment: Alignment.center,
                  //         padding: EdgeInsets.only(right: 15, left: 15),
                  //         height: 45,
                  //         child: Text(
                  //           "Save",
                  //           style: FStyle.getPTS(14),
                  //         ),
                  //       )),
                  // ],
                ),
                body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _inputItem(logic, context),
                      (logic.navTitle.value == 'Account ID' ||
                              logic.navTitle.value == 'Email')
                          ? _sendCodeItem(logic, context)
                          : const SizedBox(),
                      logic.slogan.value.isNotEmpty
                          ? Padding(
                              padding: EdgeInsets.only(left: 30.w, top: 12),
                              child: Text(
                                logic.slogan.value,
                                style: FStyle.getHTS(12,
                                    color: FColor.colorGray808080),
                              ))
                          : const SizedBox(),
                      const Expanded(child: SizedBox()),
                      ButtonWidget(
                        color: FColor.colorBlue6C8AF4,
                        radius: 20,
                        margin: const EdgeInsets.only(
                            left: 36, right: 36, bottom: 8),
                        title: 'Set',
                        onTap: () {
                          logic.saveEvent(context);
                        },
                      ),
                      const SizedBox(
                        height: 100,
                      )
                    ]))));
  }

  _sendCodeItem(AccountEditPageLogic ctrl, BuildContext context) {
    return Container(
        margin: const EdgeInsets.only(top: 12),
        height: 40,
        child: BorderWidget(
            margin: EdgeInsets.only(left: 20.w, right: 20.w),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: FColor.colorGrayF2F2F2),
            child: Row(
              children: [
                Expanded(
                    child: TextField(
                  onChanged: (v) {},
                  controller: logic.codeController,
                  textAlign: TextAlign.left,
                  style: FStyle.getBTS(14.sp),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.only(bottom: 5, left: 15),
                    hintStyle: FStyle.getHTS(14.sp),
                    hintText: 'Send verification code'.tr,
                  ),
                )),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    logic.sendCode();
                  },
                  child: Container(
                    padding: const EdgeInsets.only(left: 20, right: 10),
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
            )));
  }

  _inputItem(AccountEditPageLogic ctrl, BuildContext context) {
    return SizedBox(
        height: 40,
        child: BorderWidget(
            margin: EdgeInsets.only(left: 20.w, right: 20.w),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: FColor.colorGrayF2F2F2),
            child: Row(
              children: [
                Expanded(
                    child: TextField(
                  onChanged: (v) {},
                  controller: logic.controller,
                  textAlign: TextAlign.left,
                  style: FStyle.getBTS(14.sp),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.only(top: 10, left: 15),
                    hintStyle: FStyle.getHTS(14.sp),
                    hintText: 'Please Enter'.tr,
                    suffixIcon: GestureDetector(
                      onTap: logic.cleanName,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: const FSvgImage(
                          'assets/icons_v2.1/info_shut.svg',
                          width: 13,
                          height: 15,
                        ),
                      ),
                    ),
                  ),
                )),
                logic.phoneType.value
                    ? GestureDetector(
                        onTap: () {
                          FPickers.show(
                              context,
                              logic.zoneList.value
                                  .map((element) => element.toString())
                                  .toList(),
                              logic.selectZone.value.zone!, (s) {
                            logic.changeZone(logic.zoneList.value.firstWhere(
                                (element) => element.toString() == s));
                          });
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.only(right: 5),
                              child: Text(
                                '+${logic.selectZone.value.zone.toString()}',
                                textAlign: TextAlign.right,
                                style: FStyle.getBTS(12),
                              ),
                            ),
                            const FSvgImage(
                              'assets/icons_v2.1/jiantou.svg',
                              width: 10,
                              height: 6,
                            ),
                            const SizedBox(
                              width: 10,
                            )
                          ],
                        ))
                    : const SizedBox(),
              ],
            )));
  }
}
