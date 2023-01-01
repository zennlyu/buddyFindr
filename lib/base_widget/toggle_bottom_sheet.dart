import 'dart:async';

import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/model/collar_info.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ToggleBottomSheet extends StatefulWidget {
  final Function sure;
  final CollarInfo collarInfo;
  ToggleBottomSheet(this.sure, this.collarInfo);
  static Future show(
      BuildContext context, CollarInfo collarInfo, Function sure) async {
    return showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
                topRight: Radius.circular(10), topLeft: Radius.circular(10))),
        builder: (context) {
          return ToggleBottomSheet(sure, collarInfo);
        });
  }


  @override
  _ToggleBottomSheetState createState() => _ToggleBottomSheetState();
}

class _ToggleBottomSheetState extends State<ToggleBottomSheet> {
  ToggleType currentType;
  @override
  void initState() {
    switch (widget.collarInfo.mode) {
      case 2:
        currentType = ToggleType.Roming;
        break;
      case 1:
        currentType = ToggleType.Default;
        break;
      case 0:
        currentType = ToggleType.Power;
        break;

    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
        height: MediaQuery.of(context).size.height * 0.4,
        child: Scaffold(
          body: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () => Get.back(),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  alignment: Alignment.center,
                  height: 20.w,
                  child:
                      Icon(Icons.keyboard_arrow_up, color: FColor.primeColor),

                ),
              ),
              Container(
                alignment: Alignment.centerLeft,
                height: 36,
                margin: EdgeInsets.only(bottom: 25.w, left: 31.w),
                child: Text('Device mood'.tr, style: FStyle.getBTS(20.sp)),
              ),
              GestureDetector(
                onTap: () {

                  Get.back();
                  widget.sure(2);
                },
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 51.w),
                    FSvgImage('assets/icons/setting/toggle_on_black_t.svg',
                        width: 30.w, height: 30.w, color: Colors.black),

                    SizedBox(width: 18.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Roming mood'.tr,
                            style: FStyle.getBTS(20.sp,
                                color: currentType == ToggleType.Roming
                                    ? FColor.textClick
                                    : null)),
                        SizedBox(
                          height: 5.w,
                        ),
                        Text('GPS updates: every 5 seconds'.tr,
                            style: FStyle.getHTS(14.sp,
                                color: currentType == ToggleType.Roming
                                    ? FColor.textClick
                                    : null)),
                        SizedBox(
                          height: 5.w,
                        ),
                        Text(
                          'Battery life: 2 days'.tr,
                          style: FStyle.getHTS(14.sp,
                              color: currentType == ToggleType.Roming
                                  ? FColor.textClick
                                  : null),
                        )

                      ],
                    )
                  ],
                ),
              ),
              SizedBox(height: 15.w),
              GestureDetector(
                onTap: () {

                  Get.back();
                  widget.sure(1);
                },
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 51.w),
                    FSvgImage(
                      'assets/icons/setting/toggle_off_black.svg',
                      width: 30.w,
                      height: 30.w,
                      color: Colors.black,
                    ),

                    SizedBox(width: 18.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Default mood'.tr,
                            style: FStyle.getBTS(20.sp,
                                color: currentType == ToggleType.Default
                                    ? FColor.textClick
                                    : null)),
                        SizedBox(
                          height: 5.w,
                        ),
                        Text('GPS updates: every 1 hour Battery'.tr,
                            style: FStyle.getHTS(14.sp,
                                color: currentType == ToggleType.Default
                                    ? FColor.textClick
                                    : null)),
                        SizedBox(
                          height: 5.w,
                        ),
                        Text(
                          'Battery life: 7 days'.tr,
                          style: FStyle.getHTS(14.sp,
                              color: currentType == ToggleType.Default
                                  ? FColor.textClick
                                  : null),
                        )

                      ],
                    )
                  ],
                ),
              ),
              SizedBox(height: 15.w),
              GestureDetector(
                onTap: () {

                  Get.back();
                  widget.sure(0);
                },
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 51.w),
                    FSvgImage(
                      'assets/icons/setting/toggle_on_black_b.svg',
                      width: 30.w,
                      height: 30.w,
                      color: Colors.black,
                    ),

                    SizedBox(width: 18.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Power saving mood'.tr,
                            style: FStyle.getBTS(20.sp,
                                color: currentType == ToggleType.Power
                                    ? FColor.textClick
                                    : null)),
                        SizedBox(
                          height: 5.w,
                        ),
                        Text('GPS updates: every 1 days'.tr,
                            style: FStyle.getHTS(14.sp,
                                color: currentType == ToggleType.Power
                                    ? FColor.textClick
                                    : null)),
                        SizedBox(
                          height: 5.w,
                        ),
                        Text(
                          'Battery life: 30 days'.tr,
                          style: FStyle.getHTS(14.sp,
                              color: currentType == ToggleType.Power
                                  ? FColor.textClick
                                  : null),
                        )

                      ],
                    )
                  ],
                ),
              ),
            ],
          ),
        ));
  }
}

enum ToggleType {
  Roming,
  Default,
  Power,
}

