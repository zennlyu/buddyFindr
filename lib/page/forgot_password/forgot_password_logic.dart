import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/material.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:followcat/util/countdown.dart';

class ForgotPasswordLogic extends GetxController {
  var account = ''.obs;
  var password = ''.obs;

  var eye = true.obs;
  var sendText = '${'Send'.tr}'.obs;
  bool canSendCode = true;
  var code = ''.obs;
  TextEditingController controller = TextEditingController();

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
              _countdown.start();
            }, parse: (data) {
              return data;
            }, onComplete: (d) {
              if (d) {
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

  late final Countdown _countdown = Countdown(
    seconds: 60,
    onTick: (remaining) => sendText.value = '$remaining ${'Second'.tr}',
    onFinished: () {
      sendText.value = 'Send'.tr;
      canSendCode = true;
    },
  );

  @override
  void dispose() {
    _countdown.cancel();
    super.dispose();
  }
}
