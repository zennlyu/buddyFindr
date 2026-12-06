import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/model/conf_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';

import 'package:followcat/compat/getx_shim.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/session_store.dart';

class GeneralLogic extends GetxController {
  var message = false.obs;
  var offical = false.obs;
  var petOnMap = false.obs;
  var chatNotic = true.obs;
  var followcatFeeds = false.obs;
  var emailSub = false.obs;
  var alert = false.obs;
  var lang = ''.obs;
  var unit = ''.obs;

  setOffical() {
    offical.value = !offical.value;
  }

  setPetOnMap() {
    petOnMap.value = !petOnMap.value;
    updateConf();
  }

  setChatNotic() {
    chatNotic.value = !chatNotic.value;
    updateConf();
  }

  setFollowcatFeeds() {
    followcatFeeds.value = !followcatFeeds.value;
    // updateConf();
  }

  setEmailSub() {
    emailSub.value = !emailSub.value;
    // update();
    // updateConf();
  }

  setMessage(v) {
    message.value = v;
    updateConf();
  }

  setAlert(v) {
    alert.value = v;
    //updateConf();
  }

  setLang(v) {
    lang.value = v;
    updateConf();
  }

  setUnit(v) {
    unit.value = v;
    updateConf();
  }

  @override
  void onInit() {
    AppLog.d('SessionStore().confInfo = ${SessionStore().confInfo.toJson()}');

    AppLog.d(
        '${StorageManager.sharedPreferences.getString(FStorageKey.language)}');
    lang.value =
        StorageManager.sharedPreferences.getString(FStorageKey.language) ==
                'zh_CN'
            ? 'Simplified Chinese'.tr
            : 'English';
    unit.value =
        SessionStore().confInfo.measure == 0 ? 'Imperial'.tr : 'Metric'.tr;
    offical.value = SessionStore().confInfo.recvOfficial == 1 ? true : false;
    chatNotic.value = SessionStore().confInfo.recvChat == 1 ? true : false;
    petOnMap.value = SessionStore().confInfo.visible == 1 ? true : false;
    super.onInit();
  }

  updateConf() async {
    FLoading.show();
    ConfInfo confInfo = ConfInfo(
      lang: lang.value == 'English' ? 'en_US' : 'zh_CN',
      measure: unit.value == 'Imperial'.tr ? 0 : 1,
      recvOfficial: offical.value ? 1 : 0,
      recvChat: chatNotic.value ? 1 : 0,
      visible: petOnMap.value ? 1 : 0,
    );
    await FComposer.compose(
        FService.updateConf(confInfo.toJson()),
        FRequestCallback(onSuccess: (d) {
          SessionStore().setConfInfo(confInfo);
        }, parse: (data) {
          return data;
        }));
    FLoading.dismiss();
  }
}
