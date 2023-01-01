import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/common/f_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/f_route.dart';
import 'package:get/get.dart';
import 'package:followcat/page/setting_pop_up/setting_pop_up_page.dart';
import '../../main.dart';
import 'setting_collar_logic.dart';

class SettingCollarPage extends StatelessWidget {
  CollarInfo item = Get.arguments;
  var timeStamp = new DateTime.now().millisecondsSinceEpoch;  //时间戳

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SettingCollarLogic>(
        init: SettingCollarLogic(),
        builder: (ctrl) => Scaffold(
            backgroundColor: Colors.white,
            appBar: FAppBar(
              title: 'Device Information',
            ),
            body: Column(
              children: [
                SizedBox(
                  height: 40,
                ),
                Container(
                  padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 8.w),
                  alignment: Alignment.centerLeft,
                  child: BottomLine(),
                ),
                // InkWell(
                //   onTap: FRoute.push(FRoute.deviceRename),
                //   child:  _item('Name'.tr, 'Collar'.tr, () {
                //     // FRoute.push(FRoute.deviceRename);
                //   }),
                // ),
                _itemNoTap('Model Name'.tr, 'Followcat'.tr, () {}),
                _itemNoTap('Model Color'.tr, 'Silver'.tr, () {}),
                _itemNoTap('Serial Number'.tr, '${item.cid}'.tr, () {}),
                _item('Software Version'.tr, '${item.version}'.tr, () {
                  FRoute.push(FRoute.deviceSoftwareVersion, arguments: item);
                }),
                _item('FollowCare+'.tr, 'Expires: 2022/4/8'.tr, () {}),
                // _item('Reset'.tr, ''.tr, () {}),
                Expanded(child: SizedBox()),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.only(left: 20.w, right: 20.w),
                      child: TextButton(
                        onPressed: () {
                          DetachCollarBottomSheet.show(context, item.cid);
                          },
                        child: Text("Reset", style: FStyle.getBTS(12, color: FColor.colorBlue4D5DFA)),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.only(left: 20.w, right: 20.w),
                      // child: TextButton(
                      //   onPressed: () async {
                      //     await FComposer.compose(
                      //         FService.reset(item.cid),
                      //         FRequestCallback(parse: (data) {
                      //           return data;
                      //         })
                      //     );
                      //     eventBus.fire(UpdateCollarListEvent());
                      //     Get.back();
                      //   },
                      //   child: Text("Reset暂时",
                      //       style: FStyle.getBTS(12,
                      //           color: FColor.colorBlue4D5DFA)),
                      // ),
                    )
                  ],
                )
              ],
            )
        )
    );
  }

  _item(String title, String title1, Function onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
          padding: EdgeInsets.only(left: 20.w, right: 20.w),
          alignment: Alignment.centerLeft,
          height: 65,
          child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                    margin: EdgeInsets.all(10),
                    child: Row(
                      children: [
                        Expanded(child: Text(title, style: FStyle.getBTS(16.sp))),
                        // Text(value,style: FStyle.getBTS(16.sp,color: FColor.colorGray808080)),
                        SizedBox(width: 10.w),
                        Text(title1, style: FStyle.getHTS(15.sp)),
                        Icon(Icons.keyboard_arrow_right,
                            size: 20, color: FColor.textHint),
                      ],
                    ),
                ),
                BottomLine()
              ],
            )),
    );
  }

  _itemNoTap(String title, String title1, GestureTapCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
          padding: EdgeInsets.only(left: 20.w, right: 20.w),
          alignment: Alignment.centerLeft,
          height: 65,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                margin: EdgeInsets.all(10),
                child: Row(
                  children: [
                    Expanded(child: Text(title, style: FStyle.getBTS(16.sp))),
                    // Text(value,style: FStyle.getBTS(16.sp,color: FColor.colorGray808080)),
                    SizedBox(width: 10.w),
                    Text(title1, style: FStyle.getHTS(15.sp)),
                  ],
                ),
              ),
              BottomLine()
            ],
          )),
    );
  }
}
