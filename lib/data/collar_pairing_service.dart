// ============================================================================
// collar_pairing_service.dart — network calls used while pairing a collar
// ============================================================================
// One canonical implementation shared by both pairing screens. Returns a bool
// (envelope success) so callers decide about toasts/navigation.

import 'package:followcat/model/wifi_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';

class CollarPairingService {
  CollarPairingService._();

  static Future<bool> bindCollar({
    required String cid,
    required String petId,
    String? userId,
  }) async {
    final result = await FComposer.compose(
        FService.collar({'cid': cid, 'pet_id': petId, 'userid': userId}),
        FRequestCallback(parse: (data) => data));
    return result != null;
  }

  static Future<bool> setWifi({
    required String cid,
    required String ssid,
    required String password,
  }) async {
    final result = await FComposer.compose(
        FService.setCollarHotspot(
            [WifiInfo(name: ssid, ssid: ssid, pwd: password)], 1, cid),
        FRequestCallback(parse: (data) => data));
    return result != null;
  }

  static Future<bool> setHotspot({
    required String cid,
    required String ssid,
    required String password,
  }) async {
    final result = await FComposer.compose(
        FService.setCollarHotspot(
            [WifiInfo(name: ssid, ssid: ssid, pwd: password)], 2, cid),
        FRequestCallback(parse: (data) => data));
    return result != null;
  }
}
