import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/model/wifi_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_util.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:followcat/core/app_log.dart';

class ChangeHotspotLogic extends GetxController {
  var pswdHotspot1 = ''.obs;
  var eyesHotspot1 = true.obs;
  var hotspot = ''.obs;

  var pswdHotspot2 = ''.obs;
  var eyesHotspot2 = true.obs;
  var hotspot2 = ''.obs;

  var pswdHotspot3 = ''.obs;
  var eyesHotspot3 = true.obs;
  var hotspot3 = ''.obs;
  late CollarInfo collarInfo;

  inputHotspotPassword(v, type) {
    switch (type) {
      case 1:
        pswdHotspot1.value = v;
        break;
      case 2:
        pswdHotspot2.value = v;
        break;
      case 3:
        pswdHotspot3.value = v;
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
        eyesHotspot1.value = !eyesHotspot1.value;
        break;
      case 2:
        eyesHotspot2.value = !eyesHotspot2.value;
        break;
      case 3:
        eyesHotspot3.value = !eyesHotspot3.value;

        break;
    }
  }

  okHotspot() async {
    AppLog.d('w = ${hotspot.value} p = ${pswdHotspot1.value}');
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
    if (FUtil.isNotEmptyString(hotspot3.value) &&
        FUtil.isNotEmptyString(pswdHotspot3.value)) {
      hotspotList.add(WifiInfo(ssid: hotspot3.value, pwd: pswdHotspot3.value));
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
    if (FUtil.lengthOfList(collarInfo.hotspots!) > 0) {
      hotspot.value = collarInfo.hotspots?[0].ssid ?? '';
      pswdHotspot1.value = collarInfo.hotspots?[0].pwd ?? '';
      if (FUtil.lengthOfList(collarInfo.hotspots!) > 1) {
        hotspot2.value = collarInfo.hotspots?[1].ssid ?? '';
        pswdHotspot2.value = collarInfo.hotspots?[1].pwd ?? '';
      }
      if (FUtil.lengthOfList(collarInfo.hotspots!) > 2) {
        hotspot3.value = collarInfo.hotspots?[2].ssid ?? '';
        pswdHotspot3.value = collarInfo.hotspots?[2].pwd ?? '';
      }
    }

    super.onInit();
  }
}
