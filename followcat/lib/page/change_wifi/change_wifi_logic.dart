import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/model/wifi_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_util.dart';
import 'package:flutter/foundation.dart';
import 'package:followcat/common/language.dart';
import 'package:followcat/data/app_controller.dart';
import 'package:followcat/util/nav.dart';

class ChangeWifiLogic extends AppController {
  final ValueNotifier<String> password = ValueNotifier<String>('');
  final ValueNotifier<String> wifi = ValueNotifier<String>('');

  final ValueNotifier<String> password2 = ValueNotifier<String>('');
  final ValueNotifier<String> wifi2 = ValueNotifier<String>('');

  final ValueNotifier<String> pswdHotspot1 = ValueNotifier<String>('');
  final ValueNotifier<String> hotspot = ValueNotifier<String>('');

  final ValueNotifier<String> pswdHotspot2 = ValueNotifier<String>('');
  final ValueNotifier<String> hotspot2 = ValueNotifier<String>('');

  late CollarInfo collarInfo;

  inputWifiPassword(v, type) {
    switch (type) {
      case 1:
        password.value = v;
        break;
      case 2:
        password2.value = v;
        break;
    }
  }

  inputHotspotPassword(v, type) {
    switch (type) {
      case 1:
        pswdHotspot1.value = v;
        break;
      case 2:
        pswdHotspot2.value = v;
        break;
    }
  }

  inputWifi(v, type) {
    switch (type) {
      case 1:
        wifi.value = v;
        break;
      case 2:
        wifi2.value = v;
        break;
    }
  }

  inputHotspot(v, type) {
    switch (type) {
      case 1:
        hotspot.value = v;
        break;
      case 2:
        hotspot2.value = v;
        break;
    }
  }

  okWifi() async {
    if (FUtil.isEmptyString(wifi.value) ||
        FUtil.isEmptyString(password.value)) {
      FTips.toast('Please enter the first WiFi and password'.tr);
      return;
    }
    List<WifiInfo> wifiList = [];

    wifiList.add(WifiInfo(ssid: wifi.value, pwd: password.value));
    if (FUtil.isNotEmptyString(wifi2.value) &&
        FUtil.isNotEmptyString(password2.value)) {
      wifiList.add(WifiInfo(ssid: wifi2.value, pwd: password2.value));
    }
    try {
      FLoading.show();
      await FComposer.compose(
          FService.setCollarHotspot(
              wifiList.map((e) => e.toJson()).toList(), 3, collarInfo.cid),
          FRequestCallback(onComplete: (s) {
            if (s) {
              FLoading.dismiss();
            }
          }, onSuccess: (data) async {
            FLoading.dismiss();
            collarInfo.wifis = wifiList;
            Nav.back();
          }, parse: (data) {
            return data;
          }));
    } catch (e) {
      FLoading.dismiss();
    }
  }

  okHotspot() async {
    if (FUtil.isEmptyString(hotspot.value) ||
        FUtil.isEmptyString(pswdHotspot1.value)) {
      FTips.toast('Please enter the first WiFi and pswdHotspot1'.tr);
      return;
    }
    List<WifiInfo> hotspotList = [];
    hotspotList.add(WifiInfo(ssid: hotspot.value, pwd: pswdHotspot1.value));
    if (FUtil.isNotEmptyString(hotspot2.value) &&
        FUtil.isNotEmptyString(pswdHotspot2.value)) {
      hotspotList.add(WifiInfo(ssid: hotspot2.value, pwd: pswdHotspot2.value));
    }
    try {
      FLoading.show();
      await FComposer.compose(
          FService.setCollarHotspot(
              hotspotList.map((e) => e.toJson()).toList(), 2, collarInfo.cid),
          FRequestCallback(onComplete: (s) {
            if (s) {
              FLoading.dismiss();
            }
          }, onSuccess: (data) async {
            FLoading.dismiss();
            collarInfo.hotspots = hotspotList;
            Nav.back();
          }, parse: (data) {
            return data;
          }));
    } catch (e) {
      FLoading.dismiss();
    }
  }

  @override
  void dispose() {
    password.dispose();
    wifi.dispose();
    password2.dispose();
    wifi2.dispose();
    pswdHotspot1.dispose();
    hotspot.dispose();
    pswdHotspot2.dispose();
    hotspot2.dispose();
    super.dispose();
  }

  @override
  void onInit() {
    final args = Nav.arguments;
    collarInfo = args is CollarInfo ? args : CollarInfo();
    if (FUtil.lengthOfList(collarInfo.wifis ?? []) > 0) {
      wifi.value = collarInfo.wifis![0].ssid ?? '';
      password.value = collarInfo.wifis![0].pwd ?? '';
      if (FUtil.lengthOfList(collarInfo.wifis ?? []) > 1) {
        wifi2.value = collarInfo.wifis![1].ssid ?? '';
        password2.value = collarInfo.wifis![1].pwd ?? '';
      }
    }
    if (FUtil.lengthOfList(collarInfo.hotspots ?? []) > 0) {
      hotspot.value = collarInfo.hotspots![0].ssid ?? '';
      pswdHotspot1.value = collarInfo.hotspots![0].pwd ?? '';
      if (FUtil.lengthOfList(collarInfo.hotspots ?? []) > 1) {
        hotspot2.value = collarInfo.hotspots![1].ssid ?? '';
        pswdHotspot2.value = collarInfo.hotspots![1].pwd ?? '';
      }
    }
    super.onInit();
  }
}
