import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/model/wifi_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_util.dart';
import 'package:get/get.dart';

class ChangeHotspotLogic extends GetxController {
  var pswd_hotspot1 = ''.obs;
  var eys_hotspot1 = true.obs;
  var hotspot = ''.obs;

  var pswd_hotspot2 = ''.obs;
  var eys_hotspot2 = true.obs;
  var hotspot2 = ''.obs;

  var pswd_hotspot3 = ''.obs;
  var eys_hotspot3 = true.obs;
  var hotspot3 = ''.obs;
  CollarInfo collarInfo;

  inputHotspotPassword(v, type) {
    switch (type) {
      case 1:
        pswd_hotspot1.value = v;
        break;
      case 2:
        pswd_hotspot2.value = v;
        break;
      case 3:
        pswd_hotspot3.value = v;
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
      case 3:
        hotspot3.value = v;
        break;
    }
  }

  clickHotspotEye(type) {
    switch (type) {
      case 1:
        eys_hotspot1.value = !eys_hotspot1.value;
        break;
      case 2:
        eys_hotspot2.value = !eys_hotspot2.value;
        break;
      case 3:
        eys_hotspot3.value = !eys_hotspot3.value;

        break;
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
    if (FUtil.isNotEmptyString(hotspot3.value) &&
        FUtil.isNotEmptyString(pswd_hotspot3.value)) {
      hotspotList.add(WifiInfo(ssid: hotspot3.value, pwd: pswd_hotspot3.value));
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
    if (FUtil.lengthOfList(collarInfo.hotspots) > 0) {
      hotspot.value = collarInfo.hotspots[0].ssid;
      pswd_hotspot1.value = collarInfo.hotspots[0].pwd;
      if (FUtil.lengthOfList(collarInfo.hotspots) > 1) {
        hotspot2.value = collarInfo.hotspots[1].ssid;
        pswd_hotspot2.value = collarInfo.hotspots[1].pwd;
      }
      if (FUtil.lengthOfList(collarInfo.hotspots) > 2) {
        hotspot3.value = collarInfo.hotspots[2].ssid;
        pswd_hotspot3.value = collarInfo.hotspots[2].pwd;
      }
    }

    super.onInit();
  }
}
