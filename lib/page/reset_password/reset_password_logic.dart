import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/model/user_token.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/user_data.dart';

class ResetPasswordLogic extends GetxController {
  var password1 = ''.obs;
  var password2 = ''.obs;
  var password3 = ''.obs;

  var eye1 = true.obs;

  var eye2 = true.obs;
  var eye3 = true.obs;

  TextEditingController controller = TextEditingController();

  @override
  void onInit() {
    super.onInit();
  }

  resetPassword() async {
    if (UserData().userInfo.hasPwd ?? false) {
      if (FUtil.isEmptyString(password1.value) ||
          FUtil.isEmptyString(password2.value) ||
          FUtil.isEmptyString(password3.value)) {
        FTips.toast('login_tip3'.tr);
        return;
      }
    } else {
      if (FUtil.isEmptyString(password2.value) ||
          FUtil.isEmptyString(password3.value)) {
        FTips.toast('login_tip3'.tr);
        return;
      }
    }

    if (password2.value != password3.value) {
      FTips.toast('password_tip'.tr);
      return;
    }

    await FComposer.compose(
      //之前未设置过密码  无需传code1
        (UserData().userInfo.hasPwd ?? false)
            ? FService.resetUserPwd(password1.value, password2.value)
            : FService.resetUserPwd("", password2.value),
        FRequestCallback(onSuccess: (data) async {
          FTips.toast('Set Successfully');
          Get.back();
        }, parse: (data) {
          return data;
        }));
  }
}
