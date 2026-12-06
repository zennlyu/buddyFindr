// Shared pairing actions for the two pairing screens' logic classes.
import 'package:followcat/data/collar_pairing_service.dart';
import 'package:followcat/data/session_store.dart';

mixin PairingActions {
  /// [deviceId] is the collar cid sent to the API (the UI's `cid` field is the
  /// local Bluetooth connection id).
  Future<bool> bindCollar(String deviceId, String petId) =>
      CollarPairingService.bindCollar(
          cid: deviceId, petId: petId, userId: SessionStore().userToken.userid);

  Future<bool> setCollarWifi(String cid, String ssid, String password) =>
      CollarPairingService.setWifi(cid: cid, ssid: ssid, password: password);

  Future<bool> setCollarHotspot(String cid, String ssid, String password) =>
      CollarPairingService.setHotspot(cid: cid, ssid: ssid, password: password);
}
