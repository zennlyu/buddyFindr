import 'dart:async';
import 'dart:convert';

import 'package:followcat/base_widget/border_widget.dart';
import 'package:followcat/base_widget/button_widget.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/f_color.dart';
import 'package:followcat/model/blufi_result_info.dart';
import 'package:followcat/model/wifi_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';
import 'package:blufi_plugin/blufi_plugin.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:followcat/compat/getx_shim.dart';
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
  @override
  _PairWifiPage createState() => _PairWifiPage();
}

class _PairWifiPage extends State<PairWifiPage> {
  final logic = Get.put(PairWifiLogic());
  final NetworkInfo info = NetworkInfo();
  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<ConnectivityResult> _connectivitySubscription;
  late String wifiName;
  String cid = "";
  String pet_id = "";
  String device_id = "";
  Map<String, dynamic> p = Get.arguments;
  // FRoute.push(FRoute.pairWifi, arguments: p);

  inputWifiName(v) {
    wifiName = v;
  }

  @override
  void initState() {
    initConnectivity();
    if (Get.arguments != null) {
      cid = Get.arguments['cid'];
      pet_id = Get.arguments['pet_id'];
      device_id = Get.arguments['device_id'];
      AppLog.d(
          "从 pairPage 传来的 $cid $pet_id $device_id ${SessionStore().userToken.userid}");
    }
    _connectivitySubscription =
        _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
    initPlatformState();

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
                try {
                  await FComposer.compose(
                      FService.setCollarHotspot([
                        WifiInfo(
                            name: wifiName,
                            ssid: wifiName,
                            pwd: logic.password.value)
                      ], 1, cid),
                      FRequestCallback(onSuccess: (data) async {
                        FLoading.dismiss();
                        _goTo();
                      }, parse: (data) {
                        return data;
                      }));
                } catch (e) {
                  FLoading.dismiss();
                  _goTo();
                }
              }
              break;
          }
        },
        errorCallback: (String? error) {});

    super.initState();
  }

  Future<void> initPlatformState() async {
    String platformVersion;
    // Platform messages may fail, so we use a try/catch PlatformException.
    try {
      platformVersion = (await BlufiPlugin.instance.platformVersion)!;
    } on PlatformException {
      platformVersion = 'Failed to get platform version.';
    }

    // If the widget was removed from the tree while the asynchronous platform
    // message was in flight, we want to discard the reply rather than calling
    // setState to update our non-existent appearance.
    if (mounted) return;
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
      var wifiIP = await info.getWifiIP(); // 192.168.1.43
      var wifiIPv6 =
          await info.getWifiIPv6(); // 2001:0db8:85a3:0000:0000:8a2e:0370:7334
      var wifiSubmask = await info.getWifiSubmask(); // 255.255.255.0
      var wifiBroadcast = await info.getWifiBroadcast(); // 192.168.1.255
      var wifiGateway = await info.getWifiGatewayIP();
      AppLog.d('wifiName = $wifiName wifiBSSID = $wifiBSSID');
      setState(() {});
    }
  }

  bindCollar(cid) async {
    await FComposer.compose(
        FService.collar({
          'cid': device_id,
          'pet_id': pet_id,
          "userid": SessionStore().userToken.userid
        }),
        FRequestCallback(onSuccess: (data) async {
          FTips.toast('blufi_success'.tr);
          await PetStore().refreshCollars();
        }, parse: (data) {
          return data;
        }));
    FLoading.dismiss();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PairWifiLogic>(
        init: PairWifiLogic(),
        builder: (ctrl) => Scaffold(
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NavBackItem(),
                  SizedBox(height: 20),
                  Container(
                    alignment: Alignment.centerLeft,
                    margin: EdgeInsets.only(left: 33),
                    child: Text('Network setting',
                        style: FStyle.getBTS(36.sp),
                        textAlign: TextAlign.center),
                  ),
                  SizedBox(height: 40.w),
                  Container(
                    alignment: Alignment.centerLeft,
                    padding: EdgeInsets.only(bottom: 20),
                    margin: EdgeInsets.only(left: 33),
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
                      // initialValue: ctrl.wifi2.value,
                      decoration: InputDecoration(
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          contentPadding: EdgeInsets.only(left: 10),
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
                      // initialValue: ctrl.wifi2.value,
                      decoration: InputDecoration(
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          contentPadding: EdgeInsets.only(left: 10),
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
                    padding: EdgeInsets.only(bottom: 20),
                    margin: EdgeInsets.only(left: 33),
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
                      // initialValue: ctrl.wifi2.value,
                      decoration: InputDecoration(
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          contentPadding: EdgeInsets.only(left: 10),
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
                      // initialValue: ctrl.wifi2.value,
                      decoration: InputDecoration(
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          contentPadding: EdgeInsets.only(left: 10),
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
                    margin: EdgeInsets.only(left: 33, right: 33),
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
                      if (FUtil.isNotEmptyString(ctrl.password.value)) {
                        await FComposer.compose(
                            FService.collar({
                              'cid': device_id,
                              'pet_id': pet_id,
                              "userid": SessionStore().userToken.userid
                            }),
                            FRequestCallback(onSuccess: (data) async {
                              FTips.toast('blufi_success'.tr);
                              await PetStore().refreshCollars();
                              await FComposer.compose(
                                  FService.setCollarHotspot([
                                    WifiInfo(
                                        name: logic.wifi.value,
                                        ssid: logic.wifi.value,
                                        pwd: logic.password.value)
                                  ], 1, cid),
                                  FRequestCallback(onSuccess: (data) async {
                                    AppLog.d(
                                        "设置 wifi 成功：${logic.wifi.value} + ${logic.password.value}");
                                  }, parse: (data) {
                                    return data;
                                  }));
                              await FComposer.compose(
                                  FService.setCollarHotspot([
                                    WifiInfo(
                                        name: logic.hotspot.value,
                                        ssid: logic.hotspot.value,
                                        pwd: logic.hotspotPassword.value)
                                  ], 2, cid),
                                  FRequestCallback(onSuccess: (data) async {
                                    AppLog.d(
                                        "设置热点成功：${logic.hotspot.value} + ${logic.hotspotPassword.value}");
                                  }, parse: (data) {
                                    return data;
                                  }));
                            }, parse: (data) {
                              return data;
                            }));
                        set();
                      }
                      Get.back();
                      Get.back();
                    },
                  ),
                  SizedBox(height: 50)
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
    //更新项圈数据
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
    //设置完成跳转
    if (Get.arguments != null && Get.arguments['form'] == FRoute.pairWifi) {
      //来自修改
      Get.back();
      Get.back();
    } else {
      FRoute.push(FRoute.home);
    }
  }
}
