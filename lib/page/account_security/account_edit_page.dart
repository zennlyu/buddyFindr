import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../base_widget/border_widget.dart';
import '../../base_widget/button_widget.dart';
import '../../base_widget/f_appbar.dart';
import '../../base_widget/f_image.dart';
import '../../base_widget/f_pickers.dart';
import '../../base_widget/logout_bottom_sheet.dart';
import '../../common/f_color.dart';
import '../cat_info/cat_info_logic.dart';
import 'account_edit_logic.dart';

class AccountEditPage extends StatefulWidget {
  const AccountEditPage({Key key}) : super(key: key);

  @override
  State<AccountEditPage> createState() => _AccountEditPageState();
}

class _AccountEditPageState extends State<AccountEditPage> {
  final logic = Get.put(AccountEditPageLogic());

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AccountEditPageLogic>(
        init: AccountEditPageLogic(),
        builder: (ctrl) => Obx(() => Scaffold(
            backgroundColor: Colors.white,
            appBar: FAppBar(
              title: ctrl.navTitle.value,
              // actions: [
              //   GestureDetector(
              //       onTap: () {
              //         ctrl.saveEvent(context);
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
            body:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _inputItem(ctrl, context),
              (ctrl.navTitle.value == 'Account ID' ||
                      ctrl.navTitle.value == 'Email')
                  ? _sendCodeItem(ctrl, context)
                  : SizedBox(),
              ctrl.slogan.value.isNotEmpty
                  ? Padding(
                      padding: EdgeInsets.only(left: 30.w, top: 12),
                      child: Text(
                        ctrl.slogan.value,
                        style: FStyle.getHTS(12, color: FColor.colorGray808080),
                      ))
                  : SizedBox(),
              Expanded(child: SizedBox()),
              ButtonWidget(
                color: FColor.colorBlue6C8AF4,
                radius: 20,
                margin: EdgeInsets.only(left: 36, right: 36, bottom: 8),
                title: 'Set',
                onTap: (){
                  ctrl.saveEvent(context);
                },
              ),
              SizedBox(
                height: 100,
              )
            ]))));
  }

  _sendCodeItem(AccountEditPageLogic ctrl, BuildContext context) {
    return Container(
        margin: EdgeInsets.only(top: 12),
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
                  controller: ctrl.codeController,
                  textAlign: TextAlign.left,
                  style: FStyle.getBTS(14.sp),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.only(bottom: 5, left: 15),
                    hintStyle: FStyle.getHTS(14.sp),
                    hintText: 'Send verification code'.tr,
                  ),
                )),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    ctrl.sendCode();
                  },
                  child: Container(
                    padding: EdgeInsets.only(left: 20, right: 10),
                    width: 70,
                    alignment: Alignment.center,
                    child: Text(ctrl.sendText.value,
                        style: FStyle.getBTS(14.sp,
                            color: ctrl.sendText.value == "Send"
                                ? FColor.colorBlue4D5DFA
                                : FColor.colorGrayB2B2B2)),
                  ),
                )
              ],
            )));
  }

  _inputItem(AccountEditPageLogic ctrl, BuildContext context) {
    return Container(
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
                  controller: ctrl.controller,
                  textAlign: TextAlign.left,
                  style: FStyle.getBTS(14.sp),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.only(top: 10, left: 15),
                    hintStyle: FStyle.getHTS(14.sp),
                    hintText: 'Please Enter'.tr,
                    suffixIcon: GestureDetector(
                      onTap: ctrl.cleanName,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: FSvgImage(
                          'assets/icons_v2.1/info_shut.svg',
                          width: 13,
                          height: 15,
                        ),
                      ),
                    ),
                  ),
                )),
                ctrl.phoneType.value
                    ? GestureDetector(
                        onTap: () {
                          FPickers.show(
                              context,
                              ctrl.zoneList
                                  .map((element) => element.toString())
                                  .toList(),
                              ctrl.selectZone.value.zone, (s) {
                            ctrl.changeZone(ctrl.zoneList.firstWhere(
                                (element) => element.toString() == s));
                          });
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              padding: EdgeInsets.only(right: 5),
                              child: Text(
                                '+${ctrl.selectZone.value.zone.toString()}',
                                textAlign: TextAlign.right,
                                style: FStyle.getBTS(12),
                              ),
                            ),
                            FSvgImage(
                              'assets/icons_v2.1/jiantou.svg',
                              width: 10,
                              height: 6,
                            ),
                            SizedBox(
                              width: 10,
                            )
                          ],
                        ))
                    : SizedBox(),
              ],
            )));
  }
}
