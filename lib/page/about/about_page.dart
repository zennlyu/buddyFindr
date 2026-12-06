import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'about_logic.dart';

class AboutPage extends StatelessWidget {
  final logic = Get.put(AboutLogic());

  AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AboutLogic>(
        init: AboutLogic(),
        builder: (ctrl) => Scaffold(
              appBar: const FAppBar(title: 'About'),
              backgroundColor: FColor.white,
              body: Padding(
                padding: EdgeInsets.only(left: 33.w, right: 25.w, top: 44.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Followcat'.tr, style: FStyle.getBTS(16.sp)),
                    SizedBox(height: 30.w),
                    Text('aboutCat'.tr, style: FStyle.getPTS(16.sp)),
                    SizedBox(height: 60.w),
                    Text('Privacy Policy'.tr, style: FStyle.getBTS(16.sp)),
                    SizedBox(height: 30.w),
                    Text('aboutPrivacyPolicy'.tr, style: FStyle.getPTS(16.sp)),
                  ],
                ),
              ),
            ));
  }
}
