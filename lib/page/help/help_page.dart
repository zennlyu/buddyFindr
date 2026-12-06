import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'help_logic.dart';

class HelpPage extends StatelessWidget {
  final logic = Get.put(HelpLogic());

  HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HelpLogic>(
        init: HelpLogic(),
        builder: (ctrl) => Scaffold(
              appBar: const FAppBar(
                title: "Q&A",
              ),
              backgroundColor: FColor.white,
              body: Column(
                children: [
                  const SizedBox(height: 20),
                  _item('How to connect the device'.tr, () {}),
                  _item('What if I have more than 6 cats'.tr, () {}),
                  _item('What follow-mood should I use'.tr, () {}),
                  _item('How to setup blacklist'.tr, () {}),
                  SizedBox(height: 360.w),
                  GestureDetector(
                    onTap: () {
                      FTips.toast('Feedback'.tr);
                    },
                    child: Padding(
                        padding: EdgeInsets.only(left: 33.w),
                        child: Row(
                          children: [
                            Container(
                              height: 40,
                              alignment: Alignment.bottomLeft,
                              child: Text(
                                'Feedback',
                                style: FStyle.getBTS(16.sp),
                              ),
                            ),
                            const FSvgImage('assets/icons/help_message.svg')
                          ],
                        )),
                  )
                ],
              ),
            ));
  }

  _item(String title, GestureTapCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.only(left: 20.w, right: 20.w),
        alignment: Alignment.centerLeft,
        height: 45,
        child: Row(
          children: [
            Expanded(child: Text(title, style: FStyle.getBTS(16.sp))),
            const Icon(Icons.keyboard_arrow_right,
                size: 20, color: FColor.textHint),
          ],
        ),
      ),
    );
  }
}
