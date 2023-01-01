import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/model/wifi_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_util.dart';
import 'package:get/get.dart';

class ChangeWifiLogic extends GetxController {
  var password = ''.obs;
  var wifi = ''.obs;

  var password2 = ''.obs;
  var wifi2 = ''.obs;

  var pswd_hotspot1 = ''.obs;
  var hotspot = ''.obs;

  var pswd_hotspot2 = ''.obs;
  var hotspot2 = ''.obs;

  CollarInfo collarInfo;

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
        pswd_hotspot1.value = v;
        break;
      case 2:
        pswd_hotspot2.value = v;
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
    print('w = ${wifi.value} p = ${password.value}');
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
            if (!s) {
              FLoading.dismiss();
            }
          }, onSuccess: (data) async {
            FLoading.dismiss();
            collarInfo.wifis = wifiList;
            Get.back();
          }, parse: (data) {
            return data;
          }));
    } catch (e) {
      FLoading.dismiss();
    }
  }

  okHotspot() async {
    print('w = ${hotspot.value} p = ${pswd_hotspot1.value}');
    if (FUtil.isEmptyString(hotspot.value) ||
        FUtil.isEmptyString(pswd_hotspot1.value)) {
      FTips.toast('Please enter the first WiFi and pswd_hotspot1'.tr);
      return;
    }
    List<WifiInfo> hotspotList = [];
    hotspotList.add(WifiInfo(ssid: hotspot.value, pwd: pswd_hotspot1.value));
    if (FUtil.isNotEmptyString(hotspot2.value) &&
        FUtil.isNotEmptyString(pswd_hotspot2.value)) {
      hotspotList.add(WifiInfo(ssid: hotspot2.value, pwd: pswd_hotspot2.value));
    }
    try {
      FLoading.show();
      await FComposer.compose(
          FService.setCollarHotspot(
              hotspotList.map((e) => e.toJson()).toList(), 2, collarInfo.cid),
          FRequestCallback(onComplete: (s) {
            if (!s) {
              FLoading.dismiss();
            }
          }, onSuccess: (data) async {
            FLoading.dismiss();
            collarInfo.hotspots = hotspotList;
            Get.back();
          }, parse: (data) {
            return data;
          }));
    } catch (e) {

      FLoading.dismiss();
    }
  }

  @override
  void onInit() {
    collarInfo = Get.arguments;
    if (FUtil.lengthOfList(collarInfo.wifis) > 0) {
      wifi.value = collarInfo.wifis[0].ssid;
      password.value = collarInfo.wifis[0].pwd;
      if (FUtil.lengthOfList(collarInfo.wifis) > 1) {
        wifi2.value = collarInfo.wifis[1].ssid;
        password2.value = collarInfo.wifis[1].pwd;
      }
    }
    if (FUtil.lengthOfList(collarInfo.hotspots) > 0) {
      hotspot.value = collarInfo.hotspots[0].ssid;
      pswd_hotspot1.value = collarInfo.hotspots[0].pwd;
      if (FUtil.lengthOfList(collarInfo.hotspots) > 1) {
        hotspot2.value = collarInfo.hotspots[1].ssid;
        pswd_hotspot2.value = collarInfo.hotspots[1].pwd;
      }
    }
    super.onInit();
  }
}
