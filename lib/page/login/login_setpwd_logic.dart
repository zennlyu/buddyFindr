import 'dart:async';

import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/model/user_token.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginSetPwdLogic extends GetxController {
  var eye1 = true.obs;
  var eye2 = true.obs;
  var pwd1 = "".obs;
  var pwd2 = "".obs;
  // int type = 0 ; // 1 重设密码 0为修改密码
  Timer timer;
  TextEditingController controller = TextEditingController();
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
    if(pwd1.value != pwd2.value){
      FTips.toast('Different passwords');
      return;
    }

    if (FUtil.isEmptyString(pwd1.value)||FUtil.isEmptyString(pwd2.value)) {
      FTips.toast('login_tip3'.tr);
      return;
    }

    await FComposer.compose(
        FService.resetUserPwd("", pwd2.value),
        FRequestCallback(onSuccess: (data) async {
          FTips.toast('Set Successfully');
           // FRoute.offAndToNamed(FRoute.login);
          FRoute.offAndToNamed(FRoute.home);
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
