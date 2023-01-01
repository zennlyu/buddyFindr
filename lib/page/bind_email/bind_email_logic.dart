import 'dart:async';

import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/user_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';

import 'package:get/get.dart';

class BindEmailLogic extends GetxController {
  var code = ''.obs;
  var email = ''.obs;
  var sendText = '${'send'.tr}'.obs;
  bool canSendCode = true;
  int codeLength = 60;
  Timer timer;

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
            UserInfo userInfo = UserData().userInfo;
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
            if (!d) {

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

  @override
  void onInit() {
    super.onInit();
  }
}
