import 'package:followcat/compat/getx_shim.dart';
import '../pairing_actions.dart';

class PairWifiFirstLogic extends GetxController with PairingActions {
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
