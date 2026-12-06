import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';

abstract class FDevice {
  static Future<String> getDeviceUuid() async {
    String identifier = '';
    final DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();
    try {
      if (Platform.isAndroid) {
        var build = await deviceInfoPlugin.androidInfo;
        identifier = build.id; // SSAID for Android
      } else if (Platform.isIOS) {
        var data = await deviceInfoPlugin.iosInfo;
        identifier = data.identifierForVendor ?? ''; // IDFV for iOS
      }
    } on PlatformException {}
    return identifier;
  }

  static Future<String> getDeviceName() async {
    String deviceName = '';

    final DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();
    try {
      if (Platform.isAndroid) {
        var build = await deviceInfoPlugin.androidInfo;
        deviceName = '${build.brand} ${build.model}';
      } else if (Platform.isIOS) {
        var data = await deviceInfoPlugin.iosInfo;
        deviceName = '${data.model} ${data.name}';
      }
    } on PlatformException {}

    return deviceName.isEmpty ? 'Unknown Device' : deviceName;
  }
}
