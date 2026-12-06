import 'dart:async';

import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/common/f_color.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:followcat/common/language.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import 'change_wifi_logic.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/pet_store.dart';

class ChangeWifiPage extends StatefulWidget {
  const ChangeWifiPage({super.key});

  @override
  State<ChangeWifiPage> createState() => _ChangeWifiPage();
}

class _ChangeWifiPage extends State<ChangeWifiPage> {
  final ChangeWifiLogic logic = ChangeWifiLogic();
  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<ConnectivityResult> _connectivitySubscription;
  final NetworkInfo info = NetworkInfo();

  late String wifiName;

  @override
  void initState() {
    logic.start();
    _connectivitySubscription =
        _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);

    super.initState();
  }

  Future<void> _updateConnectionStatus(ConnectivityResult result) async {
    if (result == ConnectivityResult.wifi) {
      AppLog.d('is wifi');
      _initNetworkInfo();
    }
  }

  Future<void> _initNetworkInfo() async {
    bool isGranted = await requestWifiInfoPermisson();
    if (isGranted) {
      wifiName = await info.getWifiName() ?? ''; // FooNetwork
      setState(() {});
    }
  }

  Future<bool> requestWifiInfoPermisson() async {
    // ignore: avoid_print
    AppLog.d('Checking Android permissions');
    PermissionStatus status = await Permission.location.status;
    // Blocked?
    if (status.isDenied || status.isRestricted) {
      // Ask the user to unblock
      if (await Permission.location.request().isGranted) {
        // Either the permission was already granted before or the user just granted it.
        // ignore: avoid_print
        AppLog.d('Location permission granted');
        return true;
      } else {
        // ignore: avoid_print
        AppLog.d('Location permission not granted');
        return false;
      }
    } else {
      // ignore: avoid_print
      AppLog.d('Permission already granted (previous? execution)');
      return true;
    }
  }

  @override
  void dispose() {
    logic.close();
    _connectivitySubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
        animation: logic,
        builder: (context, _) => Scaffold(
              appBar: FAppBar(title: 'Network setting'.tr),
              // bottomNavigationBar: SafeArea(
              //   child: Padding(
              //       padding: EdgeInsets.only(bottom: 20),
              //       child: ButtonWidget(
              //         height: 50,
              //         title: 'Ok'.tr,
              //         color: FColor.colorBlue4D5DFA,
              //         radius: 70,
              //         margin: EdgeInsets.symmetric(horizontal: 26.w),
              //         onTap: () => {
              //           logic.okWifi,
              //           logic.okHotspot,
              //         }
              //       )),
              //
              // ),
              body: ListView(
                children: [
                  Container(
                    // padding: EdgeInsets.symmetric(vertical: 20.w, horizontal: 20.w),
                    padding: EdgeInsets.only(left: 20.w, top: 30.w),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 20,
                        ),
                        Expanded(
                            child: Text(
                          'Wi-Fi'.tr,
                          style: FStyle.getBTS(32.sp),
                        )),
                      ],
                    ),
                  ),
                  Container(
                    // padding: EdgeInsets.symmetric(vertical: 20.w, horizontal: 20.w),
                    padding: EdgeInsets.only(left: 20.w, right: 38.w, top: 5.w),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 20,
                        ),
                        Expanded(
                            child: Text(
                          'For making sure your pet is in an online environment, Maximum 3 Wi-Fi settings are allowed.'
                              .tr,
                          style: FStyle.getHTS(12.sp),
                        )),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        EdgeInsets.symmetric(vertical: 20.w, horizontal: 20.w),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 20,
                        ),
                        Expanded(
                            child: Text(
                          'Wi-Fi1: Connecting. -${PetStore().defaultCollarInfo.networkInfo?.collarWifiInfo?.rssi} db'
                              .tr,
                          // 'Wi-Fi1: Connecting. 62 db'.tr,
                          style: FStyle.getBTS(18.sp,
                              color: FColor.colorBlue4D5DFA),
                        )),
                        // child: Text('Current mobile wifi'.tr, style: FStyle.getBTS(16.sp))),
                        // Expanded(
                        //     child: Container(
                        //   alignment: Alignment.centerLeft,
                        //   child: Text(
                        //     wifiName ?? "",
                        //     style: FStyle.getBTS(16.sp),
                        //   ),
                        // )),
                        // SizedBox(
                        //   width: 50,
                        //   child: ButtonWidget(
                        //     radius: 10.w,
                        //     height: 35.w,
                        //     margin: EdgeInsets.all(0),
                        //     title: 'copy'.tr,
                        //     onTap: () {
                        //       if (FUtil.isNotEmptyString(wifiName)) {
                        //         Clipboard.setData(
                        //             ClipboardData(text: wifiName));
                        //         FTips.toast('Copy successful');
                        //       }
                        //     },
                        //   ),
                        // )
                      ],
                    ),
                  ),
                  BorderWidget(
                    height: 40,
                    margin:
                        EdgeInsets.only(left: 36.w, right: 36.w, bottom: 9.w),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: FColor.borderBg),
                    child: TextFormField(
                      textAlign: TextAlign.left,
                      initialValue: logic.wifi.value,
                      decoration: InputDecoration(
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.only(left: 10),
                          isCollapsed: true,
                          hintText: 'First Wifi'.tr,
                          hintStyle: FStyle.getHTS(
                            14.sp,
                          )),
                      style: FStyle.getBTS(14.sp),
                      onChanged: (v) => logic.inputWifi(v, 1),
                    ),
                  ),
                  AnimatedBuilder(
                      animation: logic,
                      builder: (context, _) => BorderWidget(
                            height: 40,
                            margin: EdgeInsets.only(
                                left: 36.w, right: 36.w, bottom: 0.w),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: FColor.borderBg),
                            child: TextFormField(
                              textAlign: TextAlign.left,
                              initialValue: logic.password.value,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                contentPadding:
                                    const EdgeInsets.only(left: 10, bottom: 10),
                                hintText: 'Password'.tr,
                                hintStyle: FStyle.getHTS(
                                  14.sp,
                                ),
                              ),
                              style: FStyle.getBTS(14.sp),
                              onChanged: (v) => logic.inputWifiPassword(v, 1),
                            ),
                          )),
                  Container(
                    // padding: EdgeInsets.symmetric(vertical: 20.w, horizontal: 20.w),
                    padding: EdgeInsets.only(
                        left: 20.w, right: 38.w, bottom: 20.w, top: 20.w),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 20,
                        ),
                        Expanded(
                            child: Text(
                          'Wi-Fi2'.tr,
                          style: FStyle.getBTS(18.sp),
                        )),
                      ],
                    ),
                  ),
                  BorderWidget(
                    height: 40,
                    margin:
                        EdgeInsets.only(left: 36.w, right: 36.w, bottom: 9.w),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: FColor.borderBg),
                    child: TextFormField(
                      textAlign: TextAlign.left,
                      initialValue: logic.wifi2.value,
                      decoration: InputDecoration(
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.only(left: 10),
                          isCollapsed: true,
                          hintText: 'Second Wifi'.tr,
                          hintStyle: FStyle.getHTS(
                            14.sp,
                          )),
                      style: FStyle.getBTS(14.sp),
                      onChanged: (v) => logic.inputWifi(v, 2),
                    ),
                  ),
                  AnimatedBuilder(
                      animation: logic,
                      builder: (context, _) => BorderWidget(
                            height: 40,
                            margin: EdgeInsets.only(
                                left: 36.w, right: 36.w, bottom: 0.w),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: FColor.borderBg),
                            child: TextFormField(
                              textAlign: TextAlign.left,
                              initialValue: logic.password2.value,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                contentPadding:
                                    const EdgeInsets.only(left: 10, bottom: 10),
                                hintText: 'Password'.tr,
                                hintStyle: FStyle.getHTS(
                                  14.sp,
                                ),
                              ),
                              style: FStyle.getBTS(14.sp),
                              onChanged: (v) => logic.inputWifiPassword(v, 2),
                            ),
                          )),

                  Container(
                    // padding: EdgeInsets.symmetric(vertical: 20.w, horizontal: 20.w),
                    padding: EdgeInsets.only(left: 20.w, top: 30.w),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 20,
                        ),
                        Expanded(
                            child: Text(
                          'Hotspot'.tr,
                          style: FStyle.getBTS(32.sp),
                        )),
                      ],
                    ),
                  ),
                  Container(
                    // padding: EdgeInsets.symmetric(vertical: 20.w, horizontal: 20.w),
                    padding: EdgeInsets.only(left: 20.w, right: 38.w, top: 5.w),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 20,
                        ),
                        Expanded(
                            child: Text(
                          'Hotspot is for off-line searching. You can set your family members’ hotspot to find the lost pet together.'
                              .tr,
                          style: FStyle.getHTS(12.sp),
                        )),
                      ],
                    ),
                  ),
                  Container(
                    // padding: EdgeInsets.symmetric(vertical: 20.w, horizontal: 20.w),
                    padding: EdgeInsets.only(
                        left: 20.w, right: 38.w, bottom: 20.w, top: 20.w),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 20,
                        ),
                        Expanded(
                            child: Text(
                          'Hotspot1'.tr,
                          style: FStyle.getBTS(18.sp),
                        )),
                      ],
                    ),
                  ),
                  BorderWidget(
                    margin:
                        EdgeInsets.only(left: 36.w, right: 36.w, bottom: 9.w),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: FColor.borderBg),
                    child: TextFormField(
                      textAlign: TextAlign.left,
                      initialValue: logic.hotspot.value,
                      decoration: InputDecoration(
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.only(left: 10),
                          isCollapsed: true,
                          hintText: 'First Hotspot'.tr,
                          hintStyle: FStyle.getHTS(
                            14.sp,
                          )),
                      style: FStyle.getBTS(14.sp),
                      onChanged: (v) => logic.inputHotspot(v, 1),
                    ),
                  ),
                  AnimatedBuilder(
                      animation: logic,
                      builder: (context, _) => BorderWidget(
                            margin: EdgeInsets.only(
                              left: 36.w,
                              right: 36.w,
                            ),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: FColor.borderBg),
                            child: TextFormField(
                              textAlign: TextAlign.left,
                              initialValue: logic.pswdHotspot1.value,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                contentPadding:
                                    const EdgeInsets.only(left: 10, bottom: 10),
                                hintText: 'Password'.tr,
                                hintStyle: FStyle.getHTS(
                                  14.sp,
                                ),
                              ),
                              style: FStyle.getBTS(14.sp),
                              onChanged: (v) =>
                                  logic.inputHotspotPassword(v, 1),
                            ),
                          )),
                  // Container(height: 1,width: MediaQuery.of(context).size.width,color: Colors.grey,margin: EdgeInsets.only(bottom: 10.w)),
                  Container(
                    // padding: EdgeInsets.symmetric(vertical: 20.w, horizontal: 20.w),
                    padding: EdgeInsets.only(
                        left: 20.w, right: 38.w, bottom: 20.w, top: 20.w),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 20,
                        ),
                        Expanded(
                            child: Text(
                          'Hotspot2'.tr,
                          style: FStyle.getBTS(18.sp),
                        )),
                      ],
                    ),
                  ),
                  BorderWidget(
                    margin:
                        EdgeInsets.only(left: 36.w, right: 36.w, bottom: 9.w),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: FColor.borderBg),
                    child: TextFormField(
                      textAlign: TextAlign.left,
                      initialValue: logic.hotspot2.value,
                      decoration: InputDecoration(
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.only(left: 10),
                          isCollapsed: true,
                          hintText: 'Second Hotspot'.tr,
                          hintStyle: FStyle.getHTS(
                            14.sp,
                          )),
                      style: FStyle.getBTS(14.sp),
                      onChanged: (v) => logic.inputHotspot(v, 2),
                    ),
                  ),
                  AnimatedBuilder(
                      animation: logic,
                      builder: (context, _) => BorderWidget(
                            margin: EdgeInsets.only(
                                left: 36.w, right: 36.w, bottom: 10.w),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: FColor.borderBg),
                            child: TextFormField(
                              textAlign: TextAlign.left,
                              initialValue: logic.pswdHotspot2.value,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                contentPadding:
                                    const EdgeInsets.only(left: 10, bottom: 10),
                                hintText: 'Password'.tr,
                                hintStyle: FStyle.getHTS(
                                  14.sp,
                                ),
                              ),
                              style: FStyle.getBTS(14.sp),
                              onChanged: (v) =>
                                  logic.inputHotspotPassword(v, 2),
                            ),
                          )),
                  const SizedBox(
                    height: 30,
                  ),
                  ButtonWidget(
                    margin:
                        EdgeInsets.only(left: 36.w, right: 36.w, bottom: 10.w),
                    height: 42,
                    title: 'Subscribe'.tr,
                    color: FColor.colorBlue108,
                    radius: 30,
                    onTap: () {
                      logic.okWifi();
                      logic.okHotspot();
                      Navigator.of(context).pop();
                    },
                  ),
                  const SizedBox(
                    height: 30,
                  ),
                ],
              ),
            ));
  }
}
