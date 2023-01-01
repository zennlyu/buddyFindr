import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:get/get.dart';
import '../../base_widget/border_widget.dart';
import '../../base_widget/f_image.dart';
import '../../common/f_color.dart';

class DeviceRenamePage extends StatefulWidget {
  @override
  State<DeviceRenamePage> createState() => _DeviceRenamePageState();
}

class _DeviceRenamePageState extends State<DeviceRenamePage> {
  @override
  Widget build(context) {
    return Scaffold(
        appBar: FAppBar(
          title: 'Name',
        ),
        backgroundColor: Colors.white,
            // appBar: FAppBar(title: 'Account Security'.tr),
        body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 40,
              ),
              Container(
                  height: 40,
                  child: BorderWidget(
                      margin: EdgeInsets.only( left: 20.w, right: 20.w),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: FColor.colorGrayF2F2F2
                      ),
                      child: Row(
                        children: [
                        Expanded(
                            child: TextField(
                              onChanged: (v) {},
                              textAlign: TextAlign.left,
                              style: FStyle.getBTS(14.sp),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                contentPadding: EdgeInsets.only(top: 10,left: 15),
                                hintStyle:
                                FStyle.getHTS(14.sp),
                                hintText: 'Please Enter'.tr,
                                suffixIcon: GestureDetector(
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
                      ],
                    )
                )
              ),
            ]
        )
    );
  }
}