import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../../base_widget/f_tips.dart';
import '../../data/user_data.dart';
import '../../model/user_info.dart';
import '../../model/zone_info.dart';
import '../../network/composer/f_composer.dart';
import '../../network/composer/f_request_callback.dart';
import '../../network/service/f_service.dart';
import '../../util/f_util.dart';

class AccountEditPageLogic extends GetxController {
  var navTitle = "".obs;
  var text = "".obs;
  var slogan = "".obs;
  var hintText = "".obs;
  var selectZone = ZoneInfo().obs;
  var zoneList = <ZoneInfo>[].obs;
  var phoneType = false.obs;
  TextEditingController controller = TextEditingController();
  TextEditingController codeController = TextEditingController();
  var sendText = '${'Send'.tr}'.obs;
  Timer timer;
  bool canSendCode = true;
  int codeLength = 60;

  @override
  Future<void> onInit() async {
    navTitle.value = Get.arguments['type'];
    controller.text = Get.arguments['text'];

    if (navTitle.value == "Account ID") {
      slogan.value = "A verification code will be sent to this number";
      hintText.value = "Please Enter";
    }

    if (navTitle.value == "Phone") {
      phoneType.value = true;
    }

    if (navTitle.value == "Email") {
      slogan.value = "A verification code will be sent to this address";
      hintText.value = "name@example.com";
    }

    if (phoneType.value) {
      zoneList.value = await FComposer.compose<List<ZoneInfo>>(FService.zones(),
          FRequestCallback(parse: (data) {
        return ZoneInfo.listFromJson(data['list']);
      }));
      if (FUtil.isNotEmptyList(zoneList)) selectZone.value = zoneList[0];
    }
    super.onInit();
  }

  cleanName() {
    controller.clear();
    controller.text = '';
    update();
  }

  changeZone(ZoneInfo info) {
    selectZone.value = info;
  }

  saveEvent(BuildContext context) {
    if (navTitle.value == "Phone") {
      checkPhone(context);
    } else {
      updateInfo(context);
    }
  }

  sendUpdateID() async {
    if (FUtil.isEmptyString(controller.text)) {
      FTips.toast('Cannot be empty');
      return;
    }
    if (canSendCode) {
      try {
        canSendCode = false;
        await FComposer.compose(
            FService.updateUserAccountSendCode(),
            FRequestCallback(onSuccess: (data) {
              sendText.value = '$codeLength ${'Second'.tr}';
              print('sendText = ${sendText.value}');
              timer?.cancel();
              timer = Timer.periodic(Duration(seconds: 1), (timer) {
                if (codeLength == 0) {
                  sendText.value = 'Send'.tr;
                  timer?.cancel();
                  codeLength = 60;
                  canSendCode = true;
                  timer = null;
                } else {
                  codeLength = codeLength - 1;
                  sendText.value = '$codeLength ${'Second'.tr}';
                }
                print('sendText = ${sendText.value}');
              });
            }, parse: (data) {
              return data;
            }, onComplete: (d) {
              if (!d) {
                canSendCode = true;
              }
            }));
      } catch (e) {
        canSendCode = true;
        sendText.value = 'Send'.tr;
      }
    }
  }

  sendEmailCode() async {
    if (FUtil.isEmptyString(controller.text)) {
      FTips.toast('Cannot be empty');
      return;
    }
    if (canSendCode) {
      try {
        canSendCode = false;
        await FComposer.compose(
            FService.updateUserEmailSendCode(controller.text),
            FRequestCallback(onSuccess: (data) {
              sendText.value = '$codeLength ${'Second'.tr}';
              print('sendText = ${sendText.value}');
              timer?.cancel();
              timer = Timer.periodic(Duration(seconds: 1), (timer) {
                if (codeLength == 0) {
                  sendText.value = 'Send'.tr;
                  timer?.cancel();
                  codeLength = 60;
                  canSendCode = true;
                  timer = null;
                } else {
                  codeLength = codeLength - 1;
                  sendText.value = '$codeLength ${'Second'.tr}';
                }
                print('sendText = ${sendText.value}');
              });
            }, parse: (data) {
              return data;
            }, onComplete: (d) {
              if (!d) {
                canSendCode = true;
              }
            }));
      } catch (e) {
        canSendCode = true;
        sendText.value = 'Send'.tr;
      }
    }
  }

  sendCode() {
    if (navTitle.value == "Account ID") {
      sendUpdateID();
    }
    if (navTitle.value == "Email") {
      sendEmailCode();
    }
  }

  checkEmail(BuildContext context) async {
    try {
      FLoading.show();
      await FComposer.compose(
          FService.checkEmail(controller.text),
          FRequestCallback(onSuccess: (data) async {
            UserInfo userInfo = UserData().userInfo;
            userInfo.email = controller.text;
            await FComposer.compose(
                FService.updateUser(userInfo.toJson()),
                FRequestCallback(onSuccess: (data) async {
                  Navigator.of(context).pop(true);
                }, parse: (data) {
                  return data;
                }, onComplete: (d) {
                  FLoading.dismiss();
                }));
          }, parse: (data) {
            return data;
          }, onComplete: (d) {
            if (!d) {
              FLoading.dismiss();
            }
          }));
    } catch (e) {
      FLoading.dismiss();
    }
  }

  checkPhone(BuildContext context) async {
    try {
      FLoading.show();
      await FComposer.compose(
          FService.checkUserIphone(controller.text, selectZone.value.zone),
          FRequestCallback(onSuccess: (data) async {
            UserInfo userInfo = UserData().userInfo;
            userInfo.phone = controller.text;
            await FComposer.compose(
                updateInfo(context),
                // FService.updateUser(userInfo.toJson()),
                FRequestCallback(onSuccess: (data) async {
                  // Navigator.of(context).pop(true);
                }, parse: (data) {
                  return data;
                }, onComplete: (d) {
                  FLoading.dismiss();
                }));
          }, parse: (data) {
            return data;
          }, onComplete: (d) {
            if (!d) {
              FLoading.dismiss();
            }
          }));
    } catch (e) {
      FLoading.dismiss();
    }
  }

  updateInfo(BuildContext context) async {
    FLoading.show();
    UserInfo userInfo = UserData().userInfo;
    Map data = {};
    if (navTitle.value == "Phone") {
      if (controller.text != null) data['phone'] = controller.text;
      data['zone'] = selectZone.value.zone;
    }
    if (navTitle.value == "My name") {
      if (controller.text != null) data['name'] = controller.text;
      userInfo.name = controller.text;
    }
    if (navTitle.value == "Account ID") {
      if (controller.text != null) data['user'] = controller.text;
      userInfo.user = controller.text;
    }
    if (navTitle.value == "Email") {
      if (controller.text != null) data['email'] = controller.text;
      userInfo.email = controller.text;
    }

    if (codeController.text != null) data['vcode'] = codeController.text;
    await FComposer.compose(
        FService.updateUser(data),
        FRequestCallback(onSuccess: (data) async {
          Navigator.of(context).pop(true);
        }, parse: (data) {
          return data;
        }, onComplete: (d) {
          FLoading.dismiss();
        }));
  }
}
