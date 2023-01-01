import 'dart:async';

import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_appbar.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/util/f_util.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../base_widget/f_image.dart';
import 'change_wifi_logic.dart';

class ChangeWifiPage extends StatefulWidget {
  @override
  _ChangeWifiPage createState() => _ChangeWifiPage();
}

class _ChangeWifiPage extends State<ChangeWifiPage> {
  final logic = Get.put(ChangeWifiLogic());
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<ConnectivityResult> _connectivitySubscription;
  final NetworkInfo info = NetworkInfo();

  String wifiName;

  @override
  void initState() {
    _connectivitySubscription =
        _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);

    super.initState();
  }

  Future<void> _updateConnectionStatus(ConnectivityResult result) async {
    if (result == ConnectivityResult.wifi) {
      print('is wifi');
      _initNetworkInfo();
    }
  }

  Future<void> _initNetworkInfo() async {
    bool isGranted = await requestWifiInfoPermisson();
    if (isGranted) {
      wifiName = await info.getWifiName(); // FooNetwork
      setState(() {});
    }
  }

  Future<bool> requestWifiInfoPermisson() async {
    // ignore: avoid_print
    print('Checking Android permissions');
    PermissionStatus status = await Permission.location.status;
    // Blocked?
    if (status.isDenied || status.isRestricted) {
      // Ask the user to unblock
      if (await Permission.location.request().isGranted) {
        // Either the permission was already granted before or the user just granted it.
        // ignore: avoid_print
        print('Location permission granted');
        return true;
      } else {
        // ignore: avoid_print
        print('Location permission not granted');
        return false;
      }
    } else {
      // ignore: avoid_print
      print('Permission already granted (previous execution?)');
      return true;
    }
  }

  Widget _connectiviryTitle(String string, FStyle fstyle) {
    return Container(
      // padding: EdgeInsets.symmetric(vertical: 20.w, horizontal: 20.w),
      padding: EdgeInsets.only(left: 20.w, top: 30.w),
      child: Row(
        children: [
          SizedBox(
            width: 20,
          ),
          Expanded(
              child: Text(
            string.tr,
          )),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ChangeWifiLogic>(
        init: ChangeWifiLogic(),
        builder: (ctrl) => Scaffold(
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
              //           ctrl.okWifi,
              //           ctrl.okHotspot,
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
                          SizedBox(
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
                      padding:
                          EdgeInsets.only(left: 20.w, right: 38.w, top: 5.w),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 20,
                          ),
                          Expanded(
                              child: Text(
                            'For making sure your pet is in an online environment, Maximum 3 Wi-Fi settings are allowed.'.tr,
                            style: FStyle.getHTS(12.sp),
                          )),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                          vertical: 20.w, horizontal: 20.w),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 20,
                          ),
                          Expanded(
                              child: Text(
                            'Wi-Fi1: Connecting. -${
                                UserData().defaultCollarInfo.networkInfo == null
                                    ? 0
                                    : UserData().defaultCollarInfo.networkInfo.collarWifiInfo.rssi
                            } db'.tr,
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
                        initialValue: ctrl.wifi.value,
                        decoration: InputDecoration(
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.only(left: 10),
                            isCollapsed: true,
                            hintText: 'First Wifi'.tr,
                            hintStyle: FStyle.getHTS(
                              14.sp,
                            )),
                        style: FStyle.getBTS(14.sp),
                        onChanged: (v) => logic.inputWifi(v, 1),
                      ),
                    ),
                    Obx(() => BorderWidget(
                          height: 40,
                          margin: EdgeInsets.only(
                              left: 36.w, right: 36.w, bottom: 0.w),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: FColor.borderBg),
                          child: TextFormField(
                            textAlign: TextAlign.left,
                            initialValue: ctrl.password.value,
                            decoration: InputDecoration(
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                              contentPadding: EdgeInsets.only(left: 10, bottom: 10),
                                hintText: 'Password'.tr,
                                hintStyle: FStyle.getHTS(
                                  14.sp,
                                ),
                            ),
                            style: FStyle.getBTS(14.sp),
                            onChanged: (v) => logic.inputWifiPassword(v, 1),
                          ),
                        )
                    ),
                    Container(
                      // padding: EdgeInsets.symmetric(vertical: 20.w, horizontal: 20.w),
                      padding: EdgeInsets.only(
                          left: 20.w, right: 38.w, bottom: 20.w, top: 20.w),
                      child: Row(
                        children: [
                          SizedBox(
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
                        initialValue: ctrl.wifi2.value,
                        decoration: InputDecoration(
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.only(left: 10),
                            isCollapsed: true,
                            hintText: 'Second Wifi'.tr,
                            hintStyle: FStyle.getHTS(
                              14.sp,
                            )),
                        style: FStyle.getBTS(14.sp),
                        onChanged: (v) => logic.inputWifi(v, 2),
                      ),
                    ),
                    Obx(() => BorderWidget(
                          height: 40,
                          margin: EdgeInsets.only(
                              left: 36.w, right: 36.w, bottom: 0.w),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: FColor.borderBg),
                          child: TextFormField(
                            textAlign: TextAlign.left,
                            initialValue: ctrl.password2.value,
                            decoration: InputDecoration(
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                              contentPadding: EdgeInsets.only(left: 10, bottom: 10),
                                hintText: 'Password'.tr,
                                hintStyle: FStyle.getHTS(
                                  14.sp,
                                ),
                            ),
                            style: FStyle.getBTS(14.sp),
                            onChanged: (v) => logic.inputWifiPassword(v, 2),
                          ),
                        )
                    ),

                    Container(
                      // padding: EdgeInsets.symmetric(vertical: 20.w, horizontal: 20.w),
                      padding: EdgeInsets.only(left: 20.w, top: 30.w),
                      child: Row(
                        children: [
                          SizedBox(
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
                      padding:
                          EdgeInsets.only(left: 20.w, right: 38.w, top: 5.w),
                      child: Row(
                        children: [
                          SizedBox(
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
                          SizedBox(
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
                        initialValue: ctrl.hotspot.value,
                        decoration: InputDecoration(
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.only(left: 10),
                            isCollapsed: true,
                            hintText: 'First Hotspot'.tr,
                            hintStyle: FStyle.getHTS(
                              14.sp,
                            )),
                        style: FStyle.getBTS(14.sp),
                        onChanged: (v) => logic.inputHotspot(v, 1),
                      ),
                    ),
                    Obx(() => BorderWidget(
                          margin: EdgeInsets.only(
                            left: 36.w,
                            right: 36.w,
                          ),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: FColor.borderBg),
                          child: TextFormField(
                            textAlign: TextAlign.left,
                            initialValue: ctrl.pswd_hotspot1.value,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              contentPadding: EdgeInsets.only(left: 10, bottom: 10),
                              hintText: 'Password'.tr,
                              hintStyle: FStyle.getHTS(
                                14.sp,
                              ),
                            ),
                            style: FStyle.getBTS(14.sp),
                            onChanged: (v) => logic.inputHotspotPassword(v, 1),
                          ),
                        )),
                    // Container(height: 1,width: MediaQuery.of(context).size.width,color: Colors.grey,margin: EdgeInsets.only(bottom: 10.w)),
                    Container(
                      // padding: EdgeInsets.symmetric(vertical: 20.w, horizontal: 20.w),
                      padding: EdgeInsets.only(
                          left: 20.w, right: 38.w, bottom: 20.w, top: 20.w),
                      child: Row(
                        children: [
                          SizedBox(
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
                        initialValue: ctrl.hotspot2.value,
                        decoration: InputDecoration(
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.only(left: 10),
                            isCollapsed: true,
                            hintText: 'Second Hotspot'.tr,
                            hintStyle: FStyle.getHTS(
                              14.sp,
                            )),
                        style: FStyle.getBTS(14.sp),
                        onChanged: (v) => logic.inputHotspot(v, 2),
                      ),
                    ),
                    Obx(() => BorderWidget(
                          margin: EdgeInsets.only(
                              left: 36.w, right: 36.w, bottom: 10.w),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: FColor.borderBg),
                          child: TextFormField(
                            textAlign: TextAlign.left,
                            initialValue: ctrl.pswd_hotspot2.value,
                            decoration: InputDecoration(
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                contentPadding: EdgeInsets.only(left: 10, bottom: 10),
                                hintText: 'Password'.tr,
                                hintStyle: FStyle.getHTS(
                                  14.sp,
                                ),
                            ),
                            style: FStyle.getBTS(14.sp),
                            onChanged: (v) => logic.inputHotspotPassword(v, 2),
                          ),
                        )),
                    SizedBox(
                      height: 30,
                    ),
                    ButtonWidget(
                      margin: EdgeInsets.only(
                          left: 36.w, right: 36.w, bottom: 10.w),
                      height: 42,
                      title: 'Subscribe'.tr,
                      color: FColor.colorBlue108,
                      radius: 30,
                      onTap: () {
                        ctrl.okWifi();
                        ctrl.okHotspot();
                        Get.back();
                      },
                    ),
                    SizedBox(
                      height: 30,
                    ),
                  ],
                ),
              ),
            );
  }
}
