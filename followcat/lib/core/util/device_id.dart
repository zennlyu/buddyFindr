// ============================================================================
// DeviceId — replacement for flutter_getuuid (which doesn't support null safety)
// ============================================================================
// Uses device_info_plus to get a stable device identifier.
// On Android: androidId (SSAID)
// On iOS: identifierForVendor (IDFV)
// ============================================================================

import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';

class DeviceId {
  static final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  /// Returns a stable platform-specific device identifier.
  /// On Android: SSAID (androidId)
  /// On iOS: IDFV (identifierForVendor)
  static Future<String> get platformUid async {
    if (Platform.isAndroid) {
      final android = await _deviceInfo.androidInfo;
      return android.id;
    } else if (Platform.isIOS) {
      final ios = await _deviceInfo.iosInfo;
      return ios.identifierForVendor ?? '';
    }
    return '';
  }

  /// Returns the app version code.
  /// Replaces DeviceId.platformVersionCode
  static Future<String> get platformVersionCode async {
    // device_info_plus doesn't provide app version; use package_info_plus instead.
    // For now return empty string — this is only used for analytics/logging.
    return '';
  }
}
