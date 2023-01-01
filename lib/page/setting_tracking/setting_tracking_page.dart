import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:flutter/cupertino.dart' hide Image;
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';

import '../../common/f_color.dart';

class SettingTrackPage extends StatefulWidget {
  @override
  _SettingTrackPage createState() => new _SettingTrackPage();
}

class _SettingTrackPage extends State<SettingTrackPage> {
  List<String> items = [
    "Day",
    "Week",
    "Month"
  ];
  int current = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: FAppBar(title: 'Tracking Setting'.tr),
        body: Column(
          children: [
            SizedBox(
              height: 120,
            ),
            FImage('assets/icons/middle.png'),
            SizedBox(
              height: 120,
            ),
            ButtonWidget(
              margin: EdgeInsets.only(left: 24.w, right: 24.w),
              height: 42,
              title: 'Set'.tr,
              color: FColor.colorBlue6C8AF4,
              radius: 30,
              onTap: () {
                Get.back();
              },
            ),
          ],
        ));
  }
}
