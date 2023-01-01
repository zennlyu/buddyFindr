import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/util/f_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../base_widget/collar_bottom/collar_bottom_sheet.dart';
import '../../network/composer/f_composer.dart';
import '../../network/composer/f_request_callback.dart';
import '../../network/service/f_service.dart';
import '../../util/f_util.dart';
import 'setting_status_default_offline_logic.dart';

//自己的猫，可以编辑
class SettingStatusDefaultOfflinePage extends StatefulWidget {
  final Function openEndDrawer;
  SettingStatusDefaultOfflinePage(this.openEndDrawer);
  @override
  State<SettingStatusDefaultOfflinePage> createState() => _SettingStatusDefaultOfflinePageState();
}

class _SettingStatusDefaultOfflinePageState extends State<SettingStatusDefaultOfflinePage> {
  final logic = Get.put(SettingStatusDefaultOfflineLogic());
  CollarInfo item = UserData().collarList.length == 0 ? null : UserData().collarList[0];

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SettingStatusDefaultOfflineLogic>(
      init: SettingStatusDefaultOfflineLogic(),
      builder: (ctrl) => Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                    margin: EdgeInsets.only(left: 28.w, top: 56, right: 28.w),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Status",
                            style: FStyle.getBTS(32),
                          ),
                          Container(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  width: 35.w,
                                  height: 35.w,
                                  decoration: BoxDecoration(
                                    color: FColor.colorGrayD9D9D9, // 背景色
                                    borderRadius: BorderRadius.circular((18)),
                                  ),
                                  child: GestureDetector(
                                    onTap: () {
                                      FRoute.push(FRoute.setting, arguments: widget.openEndDrawer);},
                                    child: FSvgImage('assets/icons/setting_list.svg',
                                        width: 21.w,
                                        height: 21.w,
                                        radius: 100
                                    ),
                                  ),
                                ),
                                SizedBox(width: 20,),
                                Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    CircularPercentIndicator(
                                      radius: 28.0,
                                      lineWidth: 5.0,
                                      animation: true,
                                      percent: 0,
                                      circularStrokeCap:
                                      CircularStrokeCap.round,
                                      progressColor: FColor.colorGreenBattery,
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        widget.openEndDrawer?.call();
                                      },
                                      child: FImage('assets/icons/cat.png',
                                          width: 42.w,
                                          height: 42.w,
                                          url: UserData().defaultPetInfo?.avt,
                                          radius: 100),
                                    ),
                                  ],
                                )
                              ],
                            ),
                          ),

                        ])),
                SizedBox(height: 70.w),
                Container(
                  padding: EdgeInsets.only(left: 12, right: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Container(
                        padding: EdgeInsets.all(8),
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                            color: Colors.white, // 背景色
                            borderRadius: BorderRadius.circular((18)),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                  blurRadius: 10,
                                  offset: Offset.zero,
                                  color:
                                  Colors.grey.withOpacity(0.3))
                            ]),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {},
                            child: Container(
                              padding: EdgeInsets.all(10),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  FSvgImage('assets/icons/device_offline.svg', width: 60),
                                  Text("Device Offline", style: FStyle.getHTS(12),),
                                  Text("Check the network", style: FStyle.getHTS(12, color: FColor.colorBlue4D5DFA),),
                                ],
                              ),
                            ),
                          )
                      ),
                      Container(
                        padding: EdgeInsets.all(8),
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                            color: Colors.white, // 背景色
                            borderRadius: BorderRadius.circular((18)),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                  blurRadius: 10,
                                  offset: Offset.zero,
                                  color:
                                  Colors.grey.withOpacity(0.3))
                            ]),
                        child: Column(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceAround,
                          children: [
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              crossAxisAlignment:
                              CrossAxisAlignment.center,
                              children: [
                                Text("Device", style: FStyle.getPTS(12),),
                              ],
                            ),
                            SizedBox(
                              height: 1,
                            ),
                            GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () async {
                                  FRoute.push(FRoute.settingCollar, arguments: UserData().defaultCollarInfo);
                                },
                                child: FImage("assets/icons/product_demo.png")
                            ),
                            SizedBox(
                              height: 1,
                            ),
                            Center(
                              child: Text("KolaCollar", style: FStyle.getHTS(12),),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 30,
                ),
              ],
            )),
      ),
    );
  }
}