import 'package:flutter/foundation.dart';
import 'package:followcat/data/app_controller.dart';
import '../pairing_actions.dart';

class PairWifiFirstLogic extends AppController with PairingActions {
  final ValueNotifier<String> password = ValueNotifier<String>('');
  final ValueNotifier<bool> eye = ValueNotifier<bool>(true);
  inputPassword(v) {
    password.value = v;
  }

  clickEye() {
    eye.value = !eye.value;
  }

  @override
  void dispose() {
    password.dispose();
    eye.dispose();
    super.dispose();
  }
}
