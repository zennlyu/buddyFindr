import 'package:flutter/foundation.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/model/user_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';

import 'package:followcat/common/language.dart';
import 'package:followcat/data/app_controller.dart';
import 'package:followcat/data/session_store.dart';
import 'package:followcat/util/countdown.dart';

class BindEmailLogic extends AppController {
  late final Countdown _countdown = Countdown(
    seconds: 60,
    onTick: (remaining) => sendText.value = '$remaining ${'Second'.tr}',
    onFinished: () {
      sendText.value = 'send'.tr;
      canSendCode = true;
    },
  );

  final ValueNotifier<String> code = ValueNotifier<String>('');
  final ValueNotifier<String> email = ValueNotifier<String>('');
  final ValueNotifier<String> sendText = ValueNotifier<String>('send'.tr);
  bool canSendCode = true;

  @override
  void dispose() {
    _countdown.cancel();
    code.dispose();
    email.dispose();
    sendText.dispose();
    super.dispose();
  }

  inputEmail(v) {
    email.value = v;
  }

  inputCode(v) {
    code.value = v;
  }

  bind() async {
    try {
      FLoading.show();
      await FComposer.compose(
          FService.checkEmail(email.value),
          FRequestCallback(onSuccess: (data) async {
            UserInfo userInfo = SessionStore().userInfo;
            userInfo.email = email.value;
            await FComposer.compose(
                FService.updateUser(userInfo.toJson()),
                FRequestCallback(onSuccess: (data) async {
                  FRoute.offAndToNamed(FRoute.home);
                }, parse: (data) {
                  return data;
                }, onComplete: (d) {
                  FLoading.dismiss();
                }));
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
    if (FUtil.isEmptyString(email.value)) {
      FTips.toast('login_tip2'.tr);
      return;
    }
    if (canSendCode) {
      try {
        canSendCode = false;
        await FComposer.compose(
            FService.emailLoginSendCode(email.value),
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
}
