import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/util/f_route.dart';

import 'package:get/get.dart';

class AccountLogic extends GetxController {
  var account = ''.obs;
  var password = ''.obs;
  var eye = true.obs;
  var isNew = false.obs;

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

    FTips.toast('接口暂未提供');
    FRoute.offAndToNamed(FRoute.login);
  }

  @override
  void onInit() {
    isNew.value = Get.arguments['isNew'] ?? false;
    super.onInit();
  }
}
