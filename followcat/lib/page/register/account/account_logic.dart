import 'package:flutter/foundation.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/util/f_route.dart';

import 'package:followcat/common/language.dart';
import 'package:followcat/data/app_controller.dart';
import 'package:followcat/util/nav.dart';

class AccountLogic extends AppController {
  final ValueNotifier<String> account = ValueNotifier<String>('');
  final ValueNotifier<String> password = ValueNotifier<String>('');
  final ValueNotifier<bool> eye = ValueNotifier<bool>(true);
  final ValueNotifier<bool> isNew = ValueNotifier<bool>(false);

  inputAccount(v) {
    account.value = v;
  }

  inputPassword(v) {
    password.value = v;
  }

  clickEye() {
    eye.value = !eye.value;
  }

  next() {
    FTips.toast('Feature not available yet'.tr);
    Nav.offAndToNamed(FRoute.login);
  }

  @override
  void dispose() {
    account.dispose();
    password.dispose();
    eye.dispose();
    isNew.dispose();
    super.dispose();
  }

  @override
  void onInit() {
    final args = Nav.arguments;
    isNew.value = args is Map ? (args['isNew'] as bool? ?? false) : false;
    super.onInit();
  }
}
