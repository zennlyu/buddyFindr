import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/compat/getx_shim.dart';

import '../../base_widget/simple_confirm_dialog.dart';
import '../../base_widget/toggle_bottom_sheet.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'setting_status_logic.dart';
import 'package:followcat/core/app_log.dart';

//自己的猫，可以编辑
class SettingStatusPage extends StatelessWidget {
  final logic = Get.put(SettingStatusLogic());
  CollarInfo? item =
      UserData().collarList.length == 0 ? null : UserData().collarList[0];
  late int percent;

  getBatteryPercentage(cid) async {
    percent = await FComposer.compose(FService.particularCollar(cid),
        FRequestCallback(
      parse: (data) {
        AppLog.d("电池的电量是: " + data['battery'].toString());
        return data['battery'];
      },
    ));
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SettingStatusLogic>(
        init: SettingStatusLogic(),
        builder: (ctrl) => Scaffold(
              backgroundColor: Colors.white,
              appBar: FAppBar(title: 'Cat information'.tr),
              body: SingleChildScrollView(
                child: Obx(() => Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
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
                                          color: Colors.grey
                                              .withValues(alpha: 0.6))
                                    ]),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Text("Pet"),
                                        Icon(Icons.keyboard_arrow_right,
                                            color: FColor.primeColor),
                                      ],
                                    ),
                                    SizedBox(
                                      height: 1,
                                    ),
                                    GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () async {
                                          FRoute.push(FRoute.catDetail,
                                              arguments: ctrl.petId);
                                          AppLog.d(
                                              '终于在 status 页面传进来 cId 了呜呜呜呜呜呜 +' +
                                                  ctrl.cId);
                                        },
                                        onLongPress: () {
                                          AppLog.d('onLongPress 长按事件');
                                          FRoute.push(FRoute.album);
                                        },
                                        child: FImage('',
                                            width: 70.w,
                                            height: 70.w,
                                            url: ctrl.url.value,
                                            radius: 100)),
                                    Text("Kalaoke"),
                                  ],
                                ),
                              ),
                              ctrl.cId != null
                                  ? Container(
                                      padding: EdgeInsets.all(8),
                                      width: 150,
                                      height: 150,
                                      decoration: BoxDecoration(
                                          color: Colors.white, // 背景色
                                          borderRadius:
                                              BorderRadius.circular((18)),
                                          boxShadow: <BoxShadow>[
                                            BoxShadow(
                                                blurRadius: 10,
                                                offset: Offset.zero,
                                                color: Colors.grey
                                                    .withValues(alpha: 0.6))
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
                                              Text("Device"),
                                              Icon(Icons.keyboard_arrow_right,
                                                  color: FColor.primeColor),
                                            ],
                                          ),
                                          SizedBox(
                                            height: 1,
                                          ),
                                          GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () async {
                                              AppLog.d("获取到了" + ctrl.cId);
                                              FRoute.push(FRoute.settingCollar);
                                              // CollarBottomSheet.show(context, item);
                                            },
                                            child: CircularPercentIndicator(
                                              radius: 40.0,
                                              lineWidth: 10.0,
                                              animation: true,
                                              // percent: 0.01 * (getBatteryPercentage(ctrl.cId)),
                                              percent: 0.85,
                                              center: new Text(
                                                "85.0%",
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 20.0),
                                              ),
                                              circularStrokeCap:
                                                  CircularStrokeCap.round,
                                              progressColor: Colors.green,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : Container(
                                      padding: EdgeInsets.all(8),
                                      width: 150,
                                      height: 150,
                                      decoration: BoxDecoration(
                                          color: Colors.white, // 背景色
                                          borderRadius:
                                              BorderRadius.circular((18)),
                                          boxShadow: <BoxShadow>[
                                            BoxShadow(
                                                blurRadius: 10,
                                                offset: Offset.zero,
                                                color: Colors.grey
                                                    .withValues(alpha: 0.6))
                                          ]),
                                      child: FSvgImage(
                                          'assets/icons/setting_links.svg',
                                          width: 80),
                                      // GestureDetector(
                                      //   onTap: FRoute.push(
                                      //       FRoute.pair,
                                      //       arguments: {
                                      //         'form': FRoute.pairWifi,
                                      //         'petId': ctrl.petId},
                                      //       result: (v) {
                                      //         ctrl.update();
                                      //       }),
                                      //   child: FSvgImage(
                                      //       'assets/icons/setting_links.svg',
                                      //       width: 80
                                      //   ),
                                      // )
                                    ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 30,
                        ),
                        ctrl.cId != null
                            ? Container(
                                padding: EdgeInsets.only(left: 12, right: 12),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(8),
                                      width: 150,
                                      height: 150,
                                      decoration: BoxDecoration(
                                          color: Colors.white, // 背景色
                                          borderRadius:
                                              BorderRadius.circular((18)),
                                          boxShadow: <BoxShadow>[
                                            BoxShadow(
                                                blurRadius: 10,
                                                offset: Offset.zero,
                                                color: Colors.grey
                                                    .withValues(alpha: 0.6))
                                          ]),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text("Network"),
                                              InkWell(
                                                child: Icon(
                                                    Icons.keyboard_arrow_right),
                                                onTap: () => {
                                                  SimpleConfirmDialog.show(
                                                      context: context,
                                                      content: '',
                                                      title:
                                                          'Change wifi or hotspot'
                                                              .tr,
                                                      cancelButtonString:
                                                          'Wifi',
                                                      okButtonString: 'HotSpot',
                                                      onOK: () {
                                                        FRoute.push(
                                                            FRoute
                                                                .changeHotspot,
                                                            arguments: item);
                                                      },
                                                      onCancel: () {
                                                        FRoute.push(
                                                            FRoute.changeWifi,
                                                            arguments: item);
                                                      }),
                                                },
                                              )
                                            ],
                                          ),
                                          SizedBox(
                                            height: 1,
                                          ),
                                          GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () async {
                                                SimpleConfirmDialog.show(
                                                    context: context,
                                                    content: '',
                                                    title:
                                                        'Change wifi or hotspot'
                                                            .tr,
                                                    cancelButtonString: 'Wifi',
                                                    okButtonString: 'HotSpot',
                                                    onOK: () {
                                                      FRoute.push(
                                                          FRoute.changeHotspot,
                                                          arguments: item);
                                                    },
                                                    onCancel: () {
                                                      FRoute.push(
                                                          FRoute.changeWifi,
                                                          arguments: item);
                                                    });
                                              },
                                              child: FSvgImage(
                                                  'assets/icons/setting_wifi.svg',
                                                  width: 80)),
                                          Text("KalaoCollar"),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.all(8),
                                      width: 150,
                                      height: 150,
                                      decoration: BoxDecoration(
                                          color: Colors.white, // 背景色
                                          borderRadius:
                                              BorderRadius.circular((18)),
                                          boxShadow: <BoxShadow>[
                                            BoxShadow(
                                                blurRadius: 10,
                                                offset: Offset.zero,
                                                color: Colors.grey
                                                    .withValues(alpha: 0.6))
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
                                              Text("Cellular Data"),
                                              Icon(Icons.keyboard_arrow_right,
                                                  color: FColor.primeColor),
                                            ],
                                          ),
                                          SizedBox(
                                            height: 1,
                                          ),
                                          GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () async {
                                                FRoute.push(
                                                    FRoute.settingCellular);
                                              },
                                              child: FSvgImage(
                                                  'assets/icons/percenter.svg',
                                                  width: 130)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ))
                            : SizedBox(),
                        ctrl.cId != null
                            ? SizedBox(
                                height: 30,
                              )
                            : SizedBox(),
                        ctrl.cId != null
                            ? Container(
                                padding: EdgeInsets.only(left: 12, right: 12),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(8),
                                      width: 150,
                                      height: 150,
                                      decoration: BoxDecoration(
                                          color: Colors.white, // 背景色
                                          borderRadius:
                                              BorderRadius.circular((18)),
                                          boxShadow: <BoxShadow>[
                                            BoxShadow(
                                                blurRadius: 10,
                                                offset: Offset.zero,
                                                color: Colors.grey
                                                    .withValues(alpha: 0.6))
                                          ]),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text("Steps"),
                                              Icon(Icons.keyboard_arrow_right,
                                                  color: FColor.primeColor),
                                            ],
                                          ),
                                          SizedBox(
                                            height: 1,
                                          ),
                                          GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () async {
                                                FRoute.push(FRoute.settingPace);
                                              },
                                              child: FSvgImage(
                                                  'assets/icons/walk.svg',
                                                  width: 120)),
                                          Text("KalaoCollar"),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.all(8),
                                      width: 150,
                                      height: 150,
                                      decoration: BoxDecoration(
                                          color: Colors.white, // 背景色
                                          borderRadius:
                                              BorderRadius.circular((18)),
                                          boxShadow: <BoxShadow>[
                                            BoxShadow(
                                                blurRadius: 10,
                                                offset: Offset.zero,
                                                color: Colors.grey
                                                    .withValues(alpha: 0.6))
                                          ]),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text("Tracking"),
                                              Icon(Icons.keyboard_arrow_right,
                                                  color: FColor.primeColor),
                                            ],
                                          ),
                                          SizedBox(
                                            height: 1,
                                          ),
                                          GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () async {
                                                ToggleBottomSheet.show(context,
                                                    item ?? CollarInfo(),
                                                    (int mode) {
                                                  if (mode != (item?.mode)) {
                                                    ctrl.setMode(
                                                        item ?? CollarInfo(),
                                                        mode);
                                                  }
                                                });
                                              },
                                              child: FImage(
                                                  'assets/icons/watch.png',
                                                  width: 90)),
                                          Text("KalaoCollar"),
                                        ],
                                      ),
                                    ),
                                  ],
                                ))
                            : SizedBox(),
                        SizedBox(
                          height: 60,
                        ),
                      ],
                    )),
              ),
            ));
  }
}
