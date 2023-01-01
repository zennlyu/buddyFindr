import 'dart:async';

import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../f_tips.dart';
import 'detach_device_bottom_sheet.dart';

class CollarBottomSheet extends StatefulWidget {
  final CollarInfo collarInfo;
  CollarBottomSheet(this.collarInfo);
  static Future show(BuildContext context, CollarInfo collarInfo) async {
    print('collarInfo = ${collarInfo.cid}');
    return showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        isDismissible: false,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
                topRight: Radius.circular(10), topLeft: Radius.circular(10))),
        builder: (context) {
          return CollarBottomSheet(collarInfo);
        });
  }

  @override
  _CollarBottomSheetState createState() => _CollarBottomSheetState();
}

class _CollarBottomSheetState extends State<CollarBottomSheet> {
  @override
  Widget build(BuildContext context) {
    return AnimatedPadding(
        //showModalBottomSheet 键盘弹出时自适应
        padding: MediaQuery.of(context).viewInsets, //边距（必要）
        duration: const Duration(milliseconds: 100), //时常 （必要）
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () => Get.back(),
              behavior: HitTestBehavior.opaque,
              child: Container(
                alignment: Alignment.center,
                height: 20.w,
                child: Icon(Icons.keyboard_arrow_up, color: FColor.primeColor),
              ),
            ),
            Container(
              alignment: Alignment.centerLeft,
              height: 36,
              margin: EdgeInsets.only(bottom: 5.w, left: 31.w),
              child: Text('Device Information'.tr, style: FStyle.getBTS(20.sp)),
            ),
            Image.asset(
              'assets/icons/pair.gif',
              width: 220.w,
              height: 181.w,
            ),
            Text('Followcat 1', style: FStyle.getHTS(14.sp)),
            Text('${'Series'.tr}：N94JSDOFH1UJ344J',
                style: FStyle.getHTS(14.sp)),
            Text('${'Garantee Date'.tr}：2022/4/8', style: FStyle.getHTS(14.sp)),
            SizedBox(height: 24.w),
            Container(
              width: MediaQuery.of(context).size.width,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      _to(ChangeCollarType.edit);
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 43.w),
                      child: FSvgImage('assets/icons/edit.svg'),
                    ),
                  ),
                  Spacer(),
                  GestureDetector(
                    onTap: () {
                      _to(ChangeCollarType.remove);
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 43.w),
                      child: FSvgImage('assets/icons/remove.svg'),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 15.w),
          ],
        ));
  }

  void _to(String type) async {
    FLoading.show();
    try {
      await FComposer.compose(
          FService.detach(widget.collarInfo.cid),
          FRequestCallback(onSuccess: (data) {
            Get.back();
            DetachDeviceBottomSheet.show(context, widget.collarInfo, type);
          }, parse: (data) {
            return data;
          }));
      FLoading.dismiss();
    } catch (e) {
      FLoading.dismiss();
    }
  }
}
class ChangeCollarType {
  static String edit = 'edit';
  static String remove = 'remove';
}