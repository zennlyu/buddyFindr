import 'dart:async';

import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/model/user_token.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/material.dart';
import 'package:followcat/compat/getx_shim.dart';

import '../../data/auth_controller.dart';
import '../../util/f_route.dart';
import 'package:followcat/core/app_log.dart';

class CreateAccountLogic extends GetxController {
  var account = ''.obs;
  var email = ''.obs;
  var code = ''.obs;
  var sendText = '${'Send'.tr}'.obs;
  bool canSendCode = true;
  int codeLength = 60;

  late Timer timer;
  TextEditingController controller = TextEditingController();

  @override
  void onInit() {
    super.onInit();
  }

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
              sendText.value = '$codeLength ${'Second'.tr}';
              AppLog.d('sendText = ${sendText.value}');
              timer.cancel();
              timer = Timer.periodic(Duration(seconds: 1), (timer) {
                if (codeLength == 0) {
                  sendText.value = 'send'.tr;
                  timer.cancel();
                  codeLength = 60;
                  canSendCode = true;
                  timer = null!;
                } else {
                  codeLength = codeLength - 1;
                  sendText.value = '$codeLength ${'Second'.tr}';
                }
                AppLog.d('sendText = ${sendText.value}');
              });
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

  @override
  void dispose() {
    timer.cancel();
    timer = null!;
    super.dispose();
  }
}
