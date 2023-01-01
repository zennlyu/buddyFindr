import 'dart:async';

import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/model/user_token.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgotPasswordLogic extends GetxController {
  var account = ''.obs;
  var password = ''.obs;

  var eye = true.obs;
  var sendText = '${'Send'.tr}'.obs;
  bool canSendCode = true;
  int codeLength = 60;
  var code = ''.obs;
  Timer timer;
  TextEditingController controller = TextEditingController();
  @override
  void onInit() {
    super.onInit();
  }

  //输入框
  inputAccount(v) {
    account.value = v;
  }

  inputPassword(v) {
    password.value = v;
  }

  inputCode(v) {
    code.value = v;
  }

  clickEye() {
    eye.value = !eye.value;
  }

  sendCode() async {
    if (FUtil.isEmptyString(account.value)) {
      FTips.toast('ForgotPassword_tip2'.tr);
      return;
    }
    if (canSendCode) {
      try {
        canSendCode = false;
        await FComposer.compose(
            FService.emailResetUserPwdSendCode(account.value),
            FRequestCallback(onSuccess: (data) {
              sendText.value = '$codeLength ${'Second'.tr}';
              print('sendText = ${sendText.value}');
              timer?.cancel();
              timer = Timer.periodic(Duration(seconds: 1), (timer) {
                if (codeLength == 0) {
                  sendText.value = 'send'.tr;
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
        sendText.value = 'send'.tr;
      }
    }
  }

  forgotPassword() async {
    if (FUtil.isEmptyString(account.value)) {
      FTips.toast('login_tip2'.tr);
      return;
    }
    if (FUtil.isEmptyString(password.value)) {
      FTips.toast('login_tip3'.tr);
      return;
    }
    if (FUtil.isEmptyString(code.value)) {
      FTips.toast('login_tip4'.tr);
      return;
    }

    await FComposer.compose(
        FService.emailResetUserPwd(account.value, code.value, password.value),

        FRequestCallback(onSuccess: (data) async {
          FTips.toast('Set Successfully');
          Get.back();
        }, parse: (data) {
          return data;
        }));
  }

  @override
  void dispose() {
    timer?.cancel();
    timer = null;
    super.dispose();
  }
}
