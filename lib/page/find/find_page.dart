import 'dart:async';

import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/pic_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:udp/udp.dart';

import '../../base_widget/f_tips.dart';
import '../../network/composer/f_request_callback.dart';

import '../../util/f_util.dart';
import 'find_logic.dart';
import 'package:followcat/core/app_log.dart';

class FindPage extends StatefulWidget {
  // final Function changeSet;
  final Function openEndDrawer;
  FindPage(this.openEndDrawer);
  //   // this.changeSet,
  //   this.openEndDrawer
  // );

  @override
  _FindPage createState() => new _FindPage();
}

// class _FindPage extends State<FindPage> with AutomaticKeepAliveClientMixin {
class _FindPage extends State<FindPage> {
  late int flash;
  int pngTimerNum = 0;
  late Timer pngTimer;
  var picInfo = PicInfo().obs; //抓拍图片

  final logic = Get.put(FindLogic());

  @override
  void initState() {
    AppLog.d(Endpoint.loopback(port: Port(8082)));
    logic.getBatteryPercentage(UserData().defaultCollarInfo).then((percent) {
      percent = logic.percent;
      super.initState();
    });
    logic.update();
  }

  @override
  void dispose() {
    Get.delete<FindLogic>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FindLogic>(
      init: FindLogic(),
      builder: (ctrl) => Scaffold(
        backgroundColor: true ? Colors.black : Colors.white,
        body: UserData().isNotCollarPet(UserData().defaultPetInfo.petId)
            ? Center(
                child: Text(
                "Please pair a Followcat\n device with your pet before\n you follow it.",
                style: FStyle.getBTS(24, color: Colors.white),
                textAlign: TextAlign.center,
              ))
            : Obx(() => ((UserData().defaultCollarInfo.online == true))
                ? Stack(
                    children: [
                      ...ctrl.catInfo,
                      GoogleMap(
                        mapType: MapType.normal,
                        compassEnabled: false,
                        zoomControlsEnabled: false,
                        tiltGesturesEnabled: false,
                        myLocationEnabled: true,
                        myLocationButtonEnabled: false,
                        mapToolbarEnabled: false,
                        initialCameraPosition: ctrl.mapCenter,
                        onMapCreated: ctrl.onMapCreated,
                      ),
                      Positioned(
                        top: 50,
                        left: 30,
                        child: _typeHotspotItem(FindType.hotspot, ctrl,
                            "commusearch", context, false),
                      ),
                      Positioned(
                        top: MediaQuery.of(context).size.height / 2.5,
                        child: Container(
                          alignment: Alignment.center,
                          width: MediaQuery.of(context).size.width,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'The device is offline. \n Buttons cannot be clicked. \n \nPlease check the power/WIFI/or\n enable offline search.'
                                    .tr,
                                style:
                                    FStyle.getHTS(20.sp, color: FColor.colorC),
                                textAlign: TextAlign.center,
                              )
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 40,
                        right: 30,
                        child: GestureDetector(
                            onTap: () {
                              widget.openEndDrawer.call();
                            },
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                FImage('assets/icons/cat.png',
                                    width: 42.w,
                                    height: 42.w,
                                    url: UserData().defaultPetInfo.avt,
                                    radius: 100),
                                CircularPercentIndicator(
                                  radius: 28.0,
                                  lineWidth: 5.0,
                                  animation: true,
                                  percent: 0,
                                  // percent: ctrl.percent*0.01,
                                  circularStrokeCap: CircularStrokeCap.round,
                                  progressColor: FColor.colorGreenBattery,
                                ),
                              ],
                            )),
                      ),
                    ],
                  )
                : Stack(
                    children: [
                      ...ctrl.catInfo,
                      GoogleMap(
                        mapType: MapType.normal,
                        compassEnabled: false,
                        myLocationEnabled: true,
                        zoomControlsEnabled: false,
                        tiltGesturesEnabled: false,
                        myLocationButtonEnabled: false,
                        mapToolbarEnabled: false,
                        initialCameraPosition: ctrl.mapCenter,
                        onMapCreated: ctrl.onMapCreated,
                        markers: Set<Marker>.of(ctrl.markers.values),
                        polylines:
                            ctrl.currentType.value == FindType.focusing ||
                                    ctrl.currentType.value == FindType.finish
                                ? Set<Polyline>.of(ctrl.polylines.values)
                                : Set<Polyline>(),
                      ),
                      Positioned(
                        top: 50,
                        left: 30,
                        child: _typeHotspotItem(FindType.hotspot, ctrl,
                            "commusearch", context, true),
                      ),
                      if (ctrl.currentType.value == FindType.focusing ||
                          ctrl.currentType.value == FindType.finish)
                        Positioned(
                          top: 120,
                          child: Container(
                            alignment: Alignment.center,
                            width: MediaQuery.of(context).size.width,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Text('${ctrl.distance}${UserData().confInfo.distanceCompany}',style: FStyle.getHTS(64.sp,color: FColor.colorC)),
                                // Text('${UserData().defaultPetInfo.name} is aournd,\nplease be pationt.'.tr,style: FStyle.getHTS(24.sp,color: FColor.colorC))
                              ],
                            ),
                          ),
                        ),
                      if (ctrl.currentType.value == FindType.voice ||
                          ctrl.currentType.value == FindType.voiceFinish)
                        Positioned(
                          top: 80,
                          child: Container(
                            alignment: Alignment.center,
                            width: MediaQuery.of(context).size.width,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                    '${ctrl.distance}${UserData().confInfo.distanceCompany}',
                                    style: FStyle.getHTS(64.sp,
                                        color: FColor.colorC)),
                                Text(
                                    'Hold the buttom, and Listen \n carefully to the buzzing...'
                                        .tr,
                                    style: FStyle.getHTS(24.sp,
                                        color: FColor.colorC))
                              ],
                            ),
                          ),
                        ),
                      // if(ctrl.currentType.value == FindType.hotspot)
                      //   Positioned(
                      //     top: 120,
                      //     child: Container(
                      //       alignment: Alignment.center,
                      //       width: MediaQuery.of(context).size.width,
                      //       padding: EdgeInsets.symmetric(horizontal: 20.w),
                      //       child: Column(
                      //         mainAxisSize: MainAxisSize.min,
                      //         crossAxisAlignment: CrossAxisAlignment.center,
                      //         mainAxisAlignment: MainAxisAlignment.center,
                      //         children: [
                      //           Text('Broadcasting'.tr,style: FStyle.getHTS(48.sp,color: FColor.colorC)),
                      //           Text('This point shows the last position of your cat'.tr,style: FStyle.getHTS(24.sp,color: FColor.colorC),textAlign: TextAlign.center),
                      //           FSvgImage('assets/icons/wifi_1.svg'),
                      //         ],
                      //       ),
                      //     ),
                      //   ),
                      Positioned(
                        top: 40,
                        right: 30,
                        child: GestureDetector(
                            onTap: () {
                              widget.openEndDrawer.call();
                            },
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                FImage('assets/icons/cat.png',
                                    width: 42.w,
                                    height: 42.w,
                                    url: UserData().defaultPetInfo.avt,
                                    radius: 100),
                                CircularPercentIndicator(
                                  radius: 28.0,
                                  lineWidth: 5.0,
                                  animation: true,
                                  percent:
                                      (UserData().defaultCollarInfo.battery ??
                                              0) *
                                          0.01,
                                  // percent: ctrl.percent*0.01,
                                  circularStrokeCap: CircularStrokeCap.round,
                                  progressColor: FColor.colorGreenBattery,
                                ),
                              ],
                            )),
                      ),
                      Positioned(
                          bottom: 30.w,
                          right: 10,
                          child: Container(
                            height: 400,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                FindType.values == FindType.hotspot ||
                                        ctrl.areWeInOfflineMode == true
                                    ? _typeHotSpotVoiceItem(ctrl, context)
                                    : _typeVoiceItem(
                                        FindType.voice, ctrl, 'voice', context),
                                SizedBox(
                                  height: 20,
                                ),
                                FindType.values == FindType.hotspot ||
                                        ctrl.areWeInOfflineMode == true
                                    ? _typeHotSpotPhotoItem(
                                        FindType.camera, ctrl, 'photo', context)
                                    : _typePhotoItem(FindType.camera, ctrl,
                                        'photo', context),
                                SizedBox(
                                  height: 20,
                                ),
                                FindType.values == FindType.hotspot ||
                                        ctrl.areWeInOfflineMode == true
                                    ? _typeHotSpotCameraItem(FindType.camera,
                                        ctrl, 'camera', context)
                                    : _typeCameraItem(FindType.camera, ctrl,
                                        'camera', context),
                                Expanded(child: SizedBox()),
                                FindType.values == FindType.hotspot ||
                                        ctrl.areWeInOfflineMode == true
                                    ? _typeHotSpotFocusingItem(
                                        FindType.focusing,
                                        ctrl,
                                        'focusing',
                                        context)
                                    : _typeFocusingItem(FindType.focusing, ctrl,
                                        'focusing', context),
                              ],
                            ),
                          ))
                    ],
                  )),
      ),
    );
  }

  Widget _typeFocusingItem(
      FindType type, FindLogic ctrl, String svg, BuildContext context) {
    return GestureDetector(
      child: FSvgImage(
          'assets/icons/$svg${ctrl.currentType.value == type ? '_on' : '_black'}.svg'),
      onTap: () => ctrl.selectType(type, context),
    );
  }

  Widget _typeHotspotItem(FindType type, FindLogic ctrl, String svg,
      BuildContext context, bool isOnline) {
    return GestureDetector(
        child: FSvgImage(
            'assets/icons/$svg${ctrl.areWeInOfflineMode == true ? '_on' : '_black'}.svg'),
        onTap: () => {
              isOnline
                  ? {
                      ctrl.areWeInOfflineMode == true
                          ? ctrl.selectType(FindType.focusing, context)
                          : ctrl.selectType(type, context),
                      ctrl.areWeInOfflineMode = !ctrl.areWeInOfflineMode,
                      ctrl.UDPToP(),
                    }
                  : () {},
            });
  }

  Widget _typeVoiceItem(
      FindType type, FindLogic ctrl, String svg, BuildContext context) {
    return GestureDetector(
      child: FSvgImage(
        'assets/icons/$svg${ctrl.currentType.value == type ? '_black' : '_on'}.svg',
      ),
      onTap: () => ctrl.selectType(type, context),
    );
  }

  Widget _typePhotoItem(
      FindType type, FindLogic ctrl, String svg, BuildContext context) {
    return GestureDetector(
      child: FSvgImage(
          'assets/icons/$svg${ctrl.currentType.value == type ? '_on' : '_black'}.svg'),
      onTap: () => FRoute.push(FRoute.album),
    );
  }

  Widget _typeCameraItem(
      FindType type, FindLogic ctrl, String svg, BuildContext context) {
    return GestureDetector(
      child: FSvgImage(
          'assets/icons/$svg${ctrl.currentType.value == type ? '_on' : '_black'}.svg'),
      onTap: () => FRoute.push(FRoute.albumPhotoTaking),
    );
  }

  Widget _typeHotSpotFocusingItem(
      FindType type, FindLogic ctrl, String svg, BuildContext context) {
    return GestureDetector(
      child: FSvgImage('assets/icons/focusing_green.svg'),
      onTap: () {},
    );
  }

  Widget _typeHotSpotHotspotItem(FindType type, FindLogic ctrl, String svg,
      BuildContext context, bool isOnline) {
    return GestureDetector(
      child: FSvgImage('assets/icons/commusearch_on.svg'),
      onTap: () {},
    );
  }

  Widget _typeHotSpotVoiceItem(FindLogic ctrl, BuildContext context) {
    return GestureDetector(
      child: FSvgImage(
        'assets/icons/voice_green.svg',
      ),
      onTap: () {
        AppLog.d("ctrl.caller = 1;");
        ctrl.caller = 1;
      },
    );
  }

  Widget _typeHotSpotPhotoItem(
      FindType type, FindLogic ctrl, String svg, BuildContext context) {
    return GestureDetector(
      child: FSvgImage('assets/icons/photo_green.svg'),
      onTap: () {
        ctrl.caller = 3;
      },
    );
  }

  Widget _typeHotSpotCameraItem(
      FindType type, FindLogic ctrl, String svg, BuildContext context) {
    return GestureDetector(
      child: FSvgImage('assets/icons/camera_green.svg'),
      onTap: () {
        AppLog.d("ctrl.caller = 2;");
        ctrl.caller = 2;
      },
    );
  }

  //拍照
  snapshot({flash}) async {
    return;
    picInfo.value = PicInfo();
    try {
      FLoading.show();
      String picId = await FComposer.compose(
          FService.snapshot(UserData().defaultCollarInfo.cid, flash: flash),
          FRequestCallback(
              onSuccess: (data) async {},
              parse: (data) {
                if (data != null) return data['picId'];
                return null!;
              }));
      pngTimer.cancel();
      pngTimer = null!;
      pngTimerNum = 0;
      await Future.delayed(Duration(seconds: 4), () async {
        pngTimer = Timer.periodic(Duration(seconds: 2), (timer) async {
          if (pngTimerNum < 8 && FUtil.isEmptyString(picInfo.value.path!)) {
            pngTimerNum += 2;
            picInfo.value = await FComposer.compose<PicInfo>(
                    FService.getPic(picId),
                    FRequestCallback(
                        onSuccess: (data) async {},
                        showNetworkErrorToast: false,
                        parse: (data) {
                          return PicInfo.fromJson(data);
                        })) ??
                PicInfo();
          } else {
            AppLog.d(
                '拍照到获取到照片时间 = ${pngTimerNum + 4}秒 picInfo = ${FUtil.isEmptyString(picInfo.value.path!) ? '获取不到照片' : '获取到照片'}');
            if (FUtil.isEmptyString(picInfo.value.path!)) {
              FTips.toast('Photo taking failed'.tr);
            }
            FLoading.dismiss();
            pngTimer.cancel();
            pngTimer = null!;
            pngTimerNum = 0;
          }
        });
        // update();
      });
    } catch (e) {}
  }
}
