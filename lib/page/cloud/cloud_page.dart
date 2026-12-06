import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'cloud_logic.dart';

class CloudPage extends StatelessWidget {
  final logic = Get.put(CloudLogic());

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CloudLogic>(
        init: CloudLogic(),
        builder: (ctrl) => Scaffold(
              appBar: FAppBar(title: 'Followcat Cloud'.tr),
              body: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Obx(() => Column(
                      children: [
                        SizedBox(height: 40.w),
                        Container(
                          alignment: Alignment.centerLeft,
                          child:
                              Text('Storage'.tr, style: FStyle.getBTS(16.sp)),
                          padding: EdgeInsets.only(bottom: 6.w),
                        ),
                        Container(
                          alignment: Alignment.centerLeft,
                          child: RichText(
                            text: TextSpan(children: [
                              TextSpan(
                                  text: 'Photos'.tr,
                                  style: FStyle.getHTS(12.sp)),
                              TextSpan(
                                  text: ' 280MB of 500MB '.tr,
                                  style: FStyle.getHTS(12.sp,
                                      color: FColor.textClick)),
                              TextSpan(
                                  text: 'Used'.tr, style: FStyle.getHTS(12.sp)),
                            ]),
                          ),
                          padding: EdgeInsets.only(bottom: 4.w),
                        ),
                        Row(
                          children: [
                            Container(
                              height: 14.w,
                              width: 204.w,
                              color: FColor.textClick,
                            ),
                            Expanded(
                                child: Container(
                              height: 14.w,
                              color: FColor.progress,
                            )),
                          ],
                        ),
                        SizedBox(height: 40.w),
                        Container(
                          alignment: Alignment.centerLeft,
                          child:
                              Text('GNSS Data'.tr, style: FStyle.getBTS(16.sp)),
                          padding: EdgeInsets.only(bottom: 6.w),
                        ),
                        Container(
                          alignment: Alignment.centerLeft,
                          child: RichText(
                            text: TextSpan(children: [
                              TextSpan(
                                  text: 'Followcat offers '.tr,
                                  style: FStyle.getHTS(12.sp)),
                              TextSpan(
                                  text: '30 ${'days'.tr}',
                                  style: FStyle.getHTS(12.sp,
                                      color: FColor.textClick)),
                              TextSpan(
                                  text: ' GNSS data tracking.'.tr,
                                  style: FStyle.getHTS(12.sp)),
                            ]),
                          ),
                          padding: EdgeInsets.only(bottom: 80.w),
                        ),
                        _item(ctrl, context, CloudType.free),
                        _item(ctrl, context, CloudType.renews),
                        _item(ctrl, context, CloudType.life),
                      ],
                    )),
              ),
            ));
  }

  _item(CloudLogic ctrl, BuildContext context, CloudType type) {
    String title, value;
    switch (type) {
      case CloudType.free:
        title = '30 Days + 1 GB';
        value = 'Free'.tr;
        break;
      case CloudType.renews:
        title = '1 ${'Years'.tr} + 10 GB';
        value = '\$0.99 ${'Per month'.tr}';
        break;
      case CloudType.life:
        title = 'Life time+ Ulimited'.tr;
        value = '\$0.99 ${'Per month'.tr}';
        break;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => ctrl.setType(type),
      child: Container(
        alignment: Alignment.center,
        height: 48.w,
        margin: EdgeInsets.only(bottom: 10.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3.w),
          color: FColor.progress,
        ),
        child: Row(
          children: [
            Container(
              width: 160.w,
              height: 24.w,
              margin: EdgeInsets.only(right: 20.w, left: 7.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3.w),
                color: FColor.color9,
              ),
              alignment: Alignment.center,
              child: Text(
                title,
                style: FStyle.getBTS(16.sp),
              ),
            ),
            Expanded(
                child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: FStyle.getBTS(16.sp,
                        color:
                            type == ctrl.type.value ? FColor.textClick : null)),
                if (type == ctrl.type.value && type != CloudType.free)
                  Text('${'Renews'.tr} 10/14/2022', style: FStyle.getHTS(12.sp))
              ],
            )),
            if (type == ctrl.type.value)
              Icon(Icons.check, color: FColor.textClick),
            SizedBox(width: 10.w)
          ],
        ),
      ),
    );
  }
}
