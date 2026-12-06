import 'package:followcat/base_widget/tip_dialog/tip_dialog_controller.dart';
import 'package:followcat/common/f_color.dart';

import 'package:flutter/material.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TipDialog extends StatelessWidget {
  final String title;
  final bool success;
  const TipDialog(this.title, {super.key, this.success = false});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TipDialogController>(
      init: TipDialogController(),
      builder: (cl) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Container(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              success == true
                  ? Icon(Icons.check_circle, color: Colors.green, size: 50.w)
                  : Icon(Icons.report_problem_outlined,
                      color: Colors.red, size: 50.w),
              const SizedBox(height: 10),
              Text(
                title,
                style: FStyle.getPTS(16.sp),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  Get.back();
                },
                child: Container(
                  alignment: Alignment.center,
                  height: 45,
                  width: double.infinity,
                  child: Text(
                    'Ok',
                    textScaler: const TextScaler.linear(1),
                    style: FStyle.getBTS(20.sp, color: FColor.textClick),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TipBatteryDialog extends StatelessWidget {
  final String title;
  final bool success;
  const TipBatteryDialog(this.title, {super.key, this.success = false});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TipDialogController>(
      init: TipDialogController(),
      builder: (cl) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Container(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Low Battery',
                  style: FStyle.getBTS(18.sp), textAlign: TextAlign.center),
              const SizedBox(height: 10),
              Text(
                '$title of battery remaining',
                style: FStyle.getPTS(16.sp),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              Container(
                  width: MediaQuery.of(context).size.width,
                  height: 1,
                  color: const Color(0xffF8F8F8)),
              const SizedBox(height: 25),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  Get.back();
                },
                child: Container(
                  alignment: Alignment.center,
                  height: 45,
                  width: double.infinity,
                  child: Text(
                    'Low Power Mode',
                    textScaler: const TextScaler.linear(1),
                    style: FStyle.getBTS(20.sp, color: FColor.textClick),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
