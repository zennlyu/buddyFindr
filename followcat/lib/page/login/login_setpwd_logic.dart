import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/material.dart';
import 'package:followcat/common/language.dart';
import 'package:followcat/data/app_controller.dart';
import 'package:followcat/util/nav.dart';

class LoginSetPwdLogic extends AppController {
  final ValueNotifier<bool> eye1 = ValueNotifier<bool>(true);
  final ValueNotifier<bool> eye2 = ValueNotifier<bool>(true);
  final ValueNotifier<String> pwd1 = ValueNotifier<String>('');
  final ValueNotifier<String> pwd2 = ValueNotifier<String>('');
  // int type = 0 ; // 1 重设密码 0为修改密码
  TextEditingController controller = TextEditingController();

  @override
  void dispose() {
    eye1.dispose();
    eye2.dispose();
    pwd1.dispose();
    pwd2.dispose();
    super.dispose();
  }

  @override
  void onInit() {
    // if(Get.arguments['type']!=null){
    //   type = Get.arguments['type'];
    // }
    super.onInit();
  }

  clickEye1() {
    eye1.value = !eye1.value;
  }

  clickEye2() {
    eye2.value = !eye2.value;
  }

  inputPwd1(v) {
    pwd1.value = v;
  }

  inputPwd2(v) {
    pwd2.value = v;
  }

  setPassword() async {
    if (pwd1.value != pwd2.value) {
      FTips.toast('Different passwords');
      return;
    }

    if (FUtil.isEmptyString(pwd1.value) || FUtil.isEmptyString(pwd2.value)) {
      FTips.toast('login_tip3'.tr);
      return;
    }

    await FComposer.compose(
        FService.resetUserPwd("", pwd2.value),
        FRequestCallback(onSuccess: (data) async {
          FTips.toast('Set Successfully');
          // FRoute.offAndToNamed(FRoute.login);
          Nav.offAndToNamed(FRoute.home);
        }, parse: (data) {
          return data;
        }));
  }
}
