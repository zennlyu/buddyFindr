import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/conf_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';

import 'package:get/get.dart';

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
    print('UserData().confInfo = ${UserData().confInfo.toJson()}');

    print(
        '${StorageManager.sharedPreferences.getString(FStorageKey.language)}');
    lang.value =
        StorageManager.sharedPreferences.getString(FStorageKey.language) ==
                'zh_CN'
            ? '简体中文'
            : 'English';
    unit.value = UserData().confInfo.measure == 0 ? 'Imperial'.tr : 'Metric'.tr;
    offical.value = UserData().confInfo.recvOfficial == 1 ? true : false;
    chatNotic.value = UserData().confInfo.recvChat == 1 ? true : false;
    petOnMap.value = UserData().confInfo.visible == 1 ? true : false;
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
          UserData().setConfInfo(confInfo);
        }, parse: (data) {
          return data;
        }));
    FLoading.dismiss();
  }
}
