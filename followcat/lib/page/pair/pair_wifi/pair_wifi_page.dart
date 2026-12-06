import 'dart:async';
import 'dart:convert';

import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/model/blufi_result_info.dart';
import 'package:followcat/model/wifi_info.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';
import 'package:blufi_plugin/blufi_plugin.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:followcat/common/language.dart';
import 'package:followcat/util/nav.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../base_widget/f_appbar.dart';
import 'package:followcat/core/event_bus.dart';
import 'pair_wifi_logic.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/session_store.dart';
import 'package:followcat/data/pet_store.dart';

class PairWifiPage extends StatefulWidget {
  const PairWifiPage({super.key});

  @override
  State<PairWifiPage> createState() => _PairWifiPage();
}

class _PairWifiPage extends State<PairWifiPage> {
  final PairWifiLogic logic = PairWifiLogic();
  final NetworkInfo info = NetworkInfo();
  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<ConnectivityResult> _connectivitySubscription;
  late String wifiName;
  String cid = "";
  String petId = "";
  String deviceId = "";
  Map<String, dynamic> p = Nav.arguments is Map
      ? Map<String, dynamic>.from(Nav.arguments as Map)
      : <String, dynamic>{};
  // FRoute.push(FRoute.pairWifi, arguments: p);

  inputWifiName(v) {
    wifiName = v;
  }

  @override
  void initState() {
    logic.start();
    initConnectivity();
    cid = p['cid'] ?? '';
    petId = p['pet_id'] ?? '';
    deviceId = p['device_id'] ?? '';
    AppLog.d(
        "from pairPage: $cid $petId $deviceId ${SessionStore().userToken.userid}");
    _connectivitySubscription =
        _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);

    BlufiPlugin.instance.onMessageReceived(
        successCallback: (String? data) async {
          AppLog.d("success data: $data");
          Map<String, dynamic> mapData = json.decode(data ?? '');
          BlufiResultInfo info = BlufiResultInfo.fromJson(mapData);
          switch (info.key) {
            case BlufiKey.deviceStatus:
              FLoading.dismiss();
              if (info.value?.toString() != '1') {
                FLoading.dismiss();
                FTips.toast('blufi_fail_wifi'.tr);
              } else {
                FTips.toast('blufi_success_wifi'.tr);
                await logic.setCollarWifi(cid, wifiName, logic.password.value);
                FLoading.dismiss();
                _goTo();
              }
              break;
          }
        },
        errorCallback: (String? error) {});

    super.initState();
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

  Future<void> initConnectivity() async {
    ConnectivityResult result;
    try {
      result = await _connectivity.checkConnectivity();
    } on PlatformException {
      return;
    }
    if (mounted) {
      return Future.value(null);
    }
    return _updateConnectionStatus(result);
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
      wifiName = (await info.getWifiName()) ?? ''; // FooNetwork
      var wifiBSSID = await info.getWifiBSSID(); // 11:22:33:44:55:66
      AppLog.d('wifiName = $wifiName wifiBSSID = $wifiBSSID');
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
        animation: logic,
        builder: (context, _) => Scaffold(
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const NavBackItem(),
                  const SizedBox(height: 20),
                  Container(
                    alignment: Alignment.centerLeft,
                    margin: const EdgeInsets.only(left: 33),
                    child: Text('Network setting',
                        style: FStyle.getBTS(36.sp),
                        textAlign: TextAlign.center),
                  ),
                  SizedBox(height: 40.w),
                  Container(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(bottom: 20),
                    margin: const EdgeInsets.only(left: 33),
                    child: Text('Wi-Fi',
                        style: FStyle.getBTS(21.sp),
                        textAlign: TextAlign.center),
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
                      // initialValue: logic.wifi2.value,
                      decoration: InputDecoration(
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.only(left: 10),
                          isCollapsed: true,
                          hintText: 'First Wi-Fi'.tr,
                          hintStyle: FStyle.getHTS(
                            14.sp,
                          )),
                      style: FStyle.getBTS(14.sp),
                      onChanged: logic.inputWifi,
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
                      // initialValue: logic.wifi2.value,
                      decoration: InputDecoration(
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.only(left: 10),
                          isCollapsed: true,
                          hintText: 'Password'.tr,
                          hintStyle: FStyle.getHTS(
                            14.sp,
                          )),
                      style: FStyle.getBTS(14.sp),
                      onChanged: logic.inputPassword,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Container(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(bottom: 20),
                    margin: const EdgeInsets.only(left: 33),
                    child: Text('Hotspot (Emergency connection)',
                        style: FStyle.getBTS(21.sp),
                        textAlign: TextAlign.center),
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
                      // initialValue: logic.wifi2.value,
                      decoration: InputDecoration(
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.only(left: 10),
                          isCollapsed: true,
                          hintText: 'Hotspot ID *'.tr,
                          hintStyle: FStyle.getHTS(
                            14.sp,
                          )),
                      style: FStyle.getBTS(14.sp),
                      onChanged: logic.inputHotspot,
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
                      // initialValue: logic.wifi2.value,
                      decoration: InputDecoration(
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.only(left: 10),
                          isCollapsed: true,
                          hintText: 'Password *'.tr,
                          hintStyle: FStyle.getHTS(
                            14.sp,
                          )),
                      style: FStyle.getBTS(14.sp),
                      onChanged: logic.inputHotSpotPassword,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Container(
                    margin: const EdgeInsets.only(left: 33, right: 33),
                    child: Text(
                        'Please fill in your phone’s hotspot, it can be useful when in emergent case (in no WiFi and no cellular environment).',
                        style:
                            FStyle.getBTS(16.sp, color: FColor.colorBlue4D5DFA),
                        textAlign: TextAlign.left),
                  ),
                  SizedBox(height: 60.h),
                  ButtonWidget(
                    radius: 31.w,
                    height: 40,
                    color: FColor.colorBlue6C8AF4,
                    margin: EdgeInsets.symmetric(horizontal: 26.w),
                    title: 'Connect'.tr,
                    onTap: () async {
                      if (FUtil.isNotEmptyString(logic.password.value)) {
                        final bound = await logic.bindCollar(deviceId, petId);
                        if (bound) {
                          FTips.toast('blufi_success'.tr);
                          await PetStore().refreshCollars();
                          await logic.setCollarWifi(
                              cid, logic.wifi.value, logic.password.value);
                          await logic.setCollarHotspot(cid, logic.hotspot.value,
                              logic.hotspotPassword.value);
                        }
                        set();
                      }
                      if (!context.mounted) return;
                      Navigator.of(context).pop();
                      Navigator.of(context).pop();
                    },
                  ),
                  const SizedBox(height: 50)
                ],
              ),
            ));
  }

  void set() async {
    FLoading.show();
    await BlufiPlugin.instance.configProvision(
        username: logic.wifi.value, password: logic.password.value);
  }

  void _goTo() async {
    final navigator = Navigator.of(context);
    // refresh collar data
    if (FUtil.isNotEmptyList(SessionStore().userInfo.wifis ?? [])) {
      if ((SessionStore().userInfo.wifis ?? [])
          .map((e) => e.name)
          .contains(wifiName)) {
        SessionStore()
            .userInfo
            .wifis
            ?.add(WifiInfo(name: wifiName, pwd: logic.password.value));
      }
    }
    await PetStore().loadCollars();
    eventBus.fire(UpdateCollarListEvent());
    // navigate after setup
    if (p['form'] == FRoute.pairWifi) {
      // from edit flow
      navigator.pop();
      navigator.pop();
    } else {
      FRoute.push(FRoute.home);
    }
  }
}
