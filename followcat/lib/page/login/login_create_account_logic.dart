import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/model/user_token.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/material.dart';
import 'package:followcat/common/language.dart';
import 'package:followcat/data/app_controller.dart';

import '../../data/auth_controller.dart';
import '../../util/f_route.dart';
import 'package:followcat/util/countdown.dart';

class CreateAccountLogic extends AppController {
  final ValueNotifier<String> account = ValueNotifier<String>('');
  final ValueNotifier<String> email = ValueNotifier<String>('');
  final ValueNotifier<String> code = ValueNotifier<String>('');
  final ValueNotifier<String> sendText = ValueNotifier<String>('Send'.tr);
  bool canSendCode = true;

  TextEditingController controller = TextEditingController();

  //输入框
  inputAccount(v) {
    account.value = v;
  }

  inputEmail(v) {
    email.value = v;
  }

  inputCode(v) {
    code.value = v;
  }

  checkID() async {
    if (FUtil.isEmptyString(account.value)) {
      FTips.toast("The ID cannot be empty");
      return;
    }
    if (FUtil.isEmptyString(email.value)) {
      FTips.toast("The Email cannot be empty");
      return;
    }
    try {
      FLoading.show();
      await FComposer.compose(
          FService.checkUser(account.value),
          FRequestCallback(onSuccess: (data) async {
            checkEmail();
          }, parse: (data) {
            return data;
          }, onComplete: (d) {
            if (d) {
              FLoading.dismiss();
            }
          }));
    } catch (e) {
      FLoading.dismiss();
    }
  }

  checkEmail() async {
    try {
      FLoading.show();
      await FComposer.compose(
          FService.checkEmail(email.value),
          FRequestCallback(onSuccess: (data) async {
            sendCode();
          }, parse: (data) {
            return data;
          }, onComplete: (d) {
            if (d) {
              FLoading.dismiss();
            }
          }));
    } catch (e) {
      FLoading.dismiss();
    }
  }

  sendCode() async {
    if (canSendCode) {
      try {
        canSendCode = false;
        await FComposer.compose(
            FService.emailRegisterSendCode(email.value),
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
    if (FUtil.isEmptyString(email.value)) {
      FTips.toast('Please enter your Email');
      return;
    }
    if (FUtil.isEmptyString(code.value)) {
      FTips.toast('login_tip4'.tr);
      return;
    }

    await FComposer.compose<UserToken>(
        FService.emailRegister(account.value, email.value, code.value),
        FRequestCallback(onSuccess: (data) async {
          await AuthController().registerAccount(data);
          FRoute.push(FRoute.createAccountSetPwdPage);
        }, parse: (data) {
          return UserToken.fromJson(data);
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
    email.dispose();
    code.dispose();
    sendText.dispose();
    super.dispose();
  }
}
