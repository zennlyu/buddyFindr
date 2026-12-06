import 'package:flutter/foundation.dart';
import 'package:followcat/data/app_controller.dart';
import '../pairing_actions.dart';

class PairWifiLogic extends AppController with PairingActions {
  final ValueNotifier<String> password = ValueNotifier<String>('');
  final ValueNotifier<bool> eye = ValueNotifier<bool>(true);
  final ValueNotifier<String> wifi = ValueNotifier<String>('');
  final ValueNotifier<String> hotspot = ValueNotifier<String>('');
  final ValueNotifier<String> hotspotPassword = ValueNotifier<String>('');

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
}
