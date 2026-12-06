import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/material.dart';
import 'package:followcat/common/language.dart';
import 'package:followcat/data/app_controller.dart';
import 'package:followcat/util/nav.dart';
import 'package:followcat/util/countdown.dart';

class ForgotPasswordLogic extends AppController {
  final ValueNotifier<String> account = ValueNotifier<String>('');
  final ValueNotifier<String> password = ValueNotifier<String>('');

  final ValueNotifier<bool> eye = ValueNotifier<bool>(true);
  final ValueNotifier<String> sendText = ValueNotifier<String>('Send'.tr);
  bool canSendCode = true;
  final ValueNotifier<String> code = ValueNotifier<String>('');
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
          Nav.back();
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
    account.dispose();
    password.dispose();
    eye.dispose();
    sendText.dispose();
    code.dispose();
    super.dispose();
  }
}
