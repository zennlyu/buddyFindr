import 'package:followcat/compat/getx_shim.dart';

class PairWifiFirstLogic extends GetxController {
  var account = ''.obs;
  var password = ''.obs;
  var eye = true.obs;
  inputPassword(v) {
    password.value = v;
  }

  clickEye() {
    eye.value = !eye.value;
  }

  @override
  void onInit() {
    super.onInit();
  }
}
