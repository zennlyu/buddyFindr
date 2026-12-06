import 'package:followcat/base_widget/f_image.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/util/f_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/common/language.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:udp/udp.dart';

import 'find_logic.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/session_store.dart';
import 'package:followcat/data/pet_store.dart';

class FindPage extends StatefulWidget {
  // final Function changeSet;
  final Function openEndDrawer;
  const FindPage(this.openEndDrawer, {super.key});
  //   // this.changeSet,
  //   this.openEndDrawer
  // );

  @override
  State<FindPage> createState() => _FindPage();
}

// class _FindPage extends State<FindPage> with AutomaticKeepAliveClientMixin {
class _FindPage extends State<FindPage> {
  late int flash;

  final FindLogic logic = FindLogic();

  @override
  void initState() {
    logic.start();
    AppLog.d(Endpoint.loopback(port: const Port(8082)));
    logic.getBatteryPercentage(PetStore().defaultCollarInfo).then((percent) {
      percent = logic.percent;
      super.initState();
    });
    logic.update();
  }

  @override
  void dispose() {
    logic.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: logic,
      builder: (context, _) => Scaffold(
        backgroundColor: FColor.black,
        body: PetStore().isNotCollarPet(PetStore().defaultPetInfo.petId)
            ? Center(
                child: Text(
                "Please pair a Followcat\n device with your pet before\n you follow it.",
                style: FStyle.getBTS(24, color: FColor.white),
                textAlign: TextAlign.center,
              ))
            : AnimatedBuilder(
                animation: logic,
                builder: (context, _) => ((PetStore()
                            .defaultCollarInfo
                            .online ==
                        true))
                    ? Stack(
                        children: [
                          ...logic.catInfo.value,
                          GoogleMap(
                            mapType: MapType.normal,
                            style: FStyle.mapStyle,
                            compassEnabled: false,
                            zoomControlsEnabled: false,
                            tiltGesturesEnabled: false,
                            myLocationEnabled: true,
                            myLocationButtonEnabled: false,
                            mapToolbarEnabled: false,
                            initialCameraPosition: logic.mapCenter,
                            onMapCreated: logic.onMapCreated,
                          ),
                          Positioned(
                            top: 50,
                            left: 30,
                            child: _typeHotspotItem(FindType.hotspot, logic,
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
                                    style: FStyle.getHTS(20.sp,
                                        color: FColor.colorC),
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
                                        url: PetStore().defaultPetInfo.avt,
                                        radius: 100),
                                    CircularPercentIndicator(
                                      radius: 28.0,
                                      lineWidth: 5.0,
                                      animation: true,
                                      percent: 0,
                                      // percent: logic.percent*0.01,
                                      circularStrokeCap:
                                          CircularStrokeCap.round,
                                      progressColor: FColor.colorGreenBattery,
                                    ),
                                  ],
                                )),
                          ),
                        ],
                      )
                    : Stack(
                        children: [
                          ...logic.catInfo.value,
                          GoogleMap(
                            mapType: MapType.normal,
                            style: FStyle.mapStyle,
                            compassEnabled: false,
                            myLocationEnabled: true,
                            zoomControlsEnabled: false,
                            tiltGesturesEnabled: false,
                            myLocationButtonEnabled: false,
                            mapToolbarEnabled: false,
                            initialCameraPosition: logic.mapCenter,
                            onMapCreated: logic.onMapCreated,
                            markers: Set<Marker>.of(logic.markers.value.values),
                            polylines: logic.currentType.value ==
                                        FindType.focusing ||
                                    logic.currentType.value == FindType.finish
                                ? Set<Polyline>.of(logic.polylines.value.values)
                                : <Polyline>{},
                          ),
                          Positioned(
                            top: 50,
                            left: 30,
                            child: _typeHotspotItem(FindType.hotspot, logic,
                                "commusearch", context, true),
                          ),
                          if (logic.currentType.value == FindType.focusing ||
                              logic.currentType.value == FindType.finish)
                            Positioned(
                              top: 120,
                              child: Container(
                                alignment: Alignment.center,
                                width: MediaQuery.of(context).size.width,
                                child: const Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // Text('${logic.distance}${SessionStore().confInfo.distanceCompany}',style: FStyle.getHTS(64.sp,color: FColor.colorC)),
                                  ],
                                ),
                              ),
                            ),
                          if (logic.currentType.value == FindType.voice ||
                              logic.currentType.value == FindType.voiceFinish)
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
                                        '${logic.distance}${SessionStore().confInfo.distanceCompany}',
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
                          // if(logic.currentType.value == FindType.hotspot)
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
                                        url: PetStore().defaultPetInfo.avt,
                                        radius: 100),
                                    CircularPercentIndicator(
                                      radius: 28.0,
                                      lineWidth: 5.0,
                                      animation: true,
                                      percent: (PetStore()
                                                  .defaultCollarInfo
                                                  .battery ??
                                              0) *
                                          0.01,
                                      // percent: logic.percent*0.01,
                                      circularStrokeCap:
                                          CircularStrokeCap.round,
                                      progressColor: FColor.colorGreenBattery,
                                    ),
                                  ],
                                )),
                          ),
                          Positioned(
                              bottom: 30.w,
                              right: 10,
                              child: SizedBox(
                                height: 400,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    logic.currentType.value ==
                                                FindType.hotspot ||
                                            logic.areWeInOfflineMode == true
                                        ? _typeHotSpotVoiceItem(logic, context)
                                        : _typeVoiceItem(FindType.voice, logic,
                                            'voice', context),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    logic.currentType.value ==
                                                FindType.hotspot ||
                                            logic.areWeInOfflineMode == true
                                        ? _typeHotSpotPhotoItem(FindType.camera,
                                            logic, 'photo', context)
                                        : _typePhotoItem(FindType.camera, logic,
                                            'photo', context),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    logic.currentType.value ==
                                                FindType.hotspot ||
                                            logic.areWeInOfflineMode == true
                                        ? _typeHotSpotCameraItem(
                                            FindType.camera,
                                            logic,
                                            'camera',
                                            context)
                                        : _typeCameraItem(FindType.camera,
                                            logic, 'camera', context),
                                    const Expanded(child: SizedBox()),
                                    logic.currentType.value ==
                                                FindType.hotspot ||
                                            logic.areWeInOfflineMode == true
                                        ? _typeHotSpotFocusingItem(
                                            FindType.focusing,
                                            logic,
                                            'focusing',
                                            context)
                                        : _typeFocusingItem(FindType.focusing,
                                            logic, 'focusing', context),
                                  ],
                                ),
                              ))
                        ],
                      )),
      ),
    );
  }

  Widget _typeFocusingItem(
      FindType type, FindLogic logic, String svg, BuildContext context) {
    return GestureDetector(
      child: FSvgImage(
          'assets/icons/$svg${logic.currentType.value == type ? '_on' : '_black'}.svg'),
      onTap: () => logic.selectType(type, context),
    );
  }

  Widget _typeHotspotItem(FindType type, FindLogic logic, String svg,
      BuildContext context, bool isOnline) {
    return GestureDetector(
        child: FSvgImage(
            'assets/icons/$svg${logic.areWeInOfflineMode == true ? '_on' : '_black'}.svg'),
        onTap: () => {
              isOnline
                  ? {
                      logic.areWeInOfflineMode == true
                          ? logic.selectType(FindType.focusing, context)
                          : logic.selectType(type, context),
                      logic.areWeInOfflineMode = !logic.areWeInOfflineMode,
                      logic.udpToP(),
                    }
                  : () {},
            });
  }

  Widget _typeVoiceItem(
      FindType type, FindLogic logic, String svg, BuildContext context) {
    return GestureDetector(
      child: FSvgImage(
        'assets/icons/$svg${logic.currentType.value == type ? '_black' : '_on'}.svg',
      ),
      onTap: () => logic.selectType(type, context),
    );
  }

  Widget _typePhotoItem(
      FindType type, FindLogic logic, String svg, BuildContext context) {
    return GestureDetector(
      child: FSvgImage(
          'assets/icons/$svg${logic.currentType.value == type ? '_on' : '_black'}.svg'),
      onTap: () => FRoute.push(FRoute.album),
    );
  }

  Widget _typeCameraItem(
      FindType type, FindLogic logic, String svg, BuildContext context) {
    return GestureDetector(
      child: FSvgImage(
          'assets/icons/$svg${logic.currentType.value == type ? '_on' : '_black'}.svg'),
      onTap: () => FRoute.push(FRoute.albumPhotoTaking),
    );
  }

  Widget _typeHotSpotFocusingItem(
      FindType type, FindLogic logic, String svg, BuildContext context) {
    return GestureDetector(
      child: const FSvgImage('assets/icons/focusing_green.svg'),
      onTap: () {},
    );
  }

  Widget _typeHotSpotVoiceItem(FindLogic logic, BuildContext context) {
    return GestureDetector(
      child: const FSvgImage(
        'assets/icons/voice_green.svg',
      ),
      onTap: () {
        AppLog.d("logic.caller = 1;");
        logic.caller = 1;
      },
    );
  }

  Widget _typeHotSpotPhotoItem(
      FindType type, FindLogic logic, String svg, BuildContext context) {
    return GestureDetector(
      child: const FSvgImage('assets/icons/photo_green.svg'),
      onTap: () {
        logic.caller = 3;
      },
    );
  }

  Widget _typeHotSpotCameraItem(
      FindType type, FindLogic logic, String svg, BuildContext context) {
    return GestureDetector(
      child: const FSvgImage('assets/icons/camera_green.svg'),
      onTap: () {
        AppLog.d("logic.caller = 2;");
        logic.caller = 2;
      },
    );
  }
}
