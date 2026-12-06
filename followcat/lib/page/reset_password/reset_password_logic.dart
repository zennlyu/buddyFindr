import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/material.dart';
import 'package:followcat/common/language.dart';
import 'package:followcat/data/app_controller.dart';
import 'package:followcat/util/nav.dart';

import 'package:followcat/data/session_store.dart';

class ResetPasswordLogic extends AppController {
  final ValueNotifier<String> password1 = ValueNotifier<String>('');
  final ValueNotifier<String> password2 = ValueNotifier<String>('');
  final ValueNotifier<String> password3 = ValueNotifier<String>('');

  final ValueNotifier<bool> eye1 = ValueNotifier<bool>(true);

  final ValueNotifier<bool> eye2 = ValueNotifier<bool>(true);
  final ValueNotifier<bool> eye3 = ValueNotifier<bool>(true);

  TextEditingController controller = TextEditingController();

  @override
  void dispose() {
    password1.dispose();
    password2.dispose();
    password3.dispose();
    eye1.dispose();
    eye2.dispose();
    eye3.dispose();
    super.dispose();
  }

  resetPassword() async {
    if (SessionStore().userInfo.hasPwd ?? false) {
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
        (SessionStore().userInfo.hasPwd ?? false)
            ? FService.resetUserPwd(password1.value, password2.value)
            : FService.resetUserPwd("", password2.value),
        FRequestCallback(onSuccess: (data) async {
          FTips.toast('Set Successfully');
          Nav.back();
        }, parse: (data) {
          return data;
        }));
  }
}
