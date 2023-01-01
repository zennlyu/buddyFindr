import 'package:followcat/common/f_color.dart';
import 'package:followcat/util/f_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class SettingFinishedPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    Future.delayed(Duration(seconds: 1), () => FRoute.push(FRoute.home));
    return Scaffold(
      backgroundColor: FColor.primeColor,
      body: Center(
        child: Container(
            alignment: Alignment.center,
            child: Text('Thank you!\nNow let’s get \nstarted !'.tr,
                style: FStyle.getBTS(36.sp, color: Colors.white),
                textAlign: TextAlign.center)),
      ),
    );
  }
}
