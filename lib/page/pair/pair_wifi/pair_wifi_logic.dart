import 'package:followcat/compat/getx_shim.dart';
import '../pairing_actions.dart';

class PairWifiLogic extends GetxController with PairingActions {
  var account = ''.obs;
  var password = ''.obs;
  var eye = true.obs;
  var wifi = ''.obs;
  var hotspot = ''.obs;
  var hotspotPassword = ''.obs;

  inputWifi(v) {
    wifi.value = v;
  }

  inputPassword(v) {
    password.value = v;
  }

  inputHotspot(v) {
    hotspot.value = v;
  }

  inputHotSpotPassword(v) {
    hotspotPassword.value = v;
  }

  @override
  void onInit() {
    super.onInit();
  }
}
