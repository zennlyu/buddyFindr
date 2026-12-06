// ============================================================================
// location_service.dart — device location state and permissions
// ============================================================================
// Extracted verbatim from the former UserData god object so session state no longer owns geolocation.
// NOTE: APP-LOC-01 tracks a suspected inverted `serviceEnabled` check in
// ensurePermission/loginAfter; behaviour is intentionally unchanged here.

import 'package:followcat/core/app_log.dart';
import 'package:followcat/core/config/demo_config.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  static final LocationService _instance = LocationService._();
  factory LocationService() => _instance;
  LocationService._();

  final GeolocatorPlatform _platform = GeolocatorPlatform.instance;
  late Position currentPosition;
  bool serviceEnabled = true;

  Future<void> getCurrentPosition() async {
    final androidSettings = AndroidSettings(
      accuracy: LocationAccuracy.low,
      distanceFilter: 100,
      forceLocationManager: true,
      timeLimit: const Duration(seconds: 4),
    );
    currentPosition = (await _platform.getLastKnownPosition())!;
    AppLog.d(
        'currentPosition = ${currentPosition.latitude} ${currentPosition.longitude}');
    try {
      await _platform
          .getCurrentPosition(locationSettings: androidSettings)
          .then((value) {
        currentPosition = value;
        AppLog.d('currentPosition2 = ${value.latitude} ${value.longitude}');
      });
    } catch (_) {}
  }

  Future<bool> ensurePermission() async {
    if (DemoConfig.enabled) {
      // Demo mode: pretend location is granted so login can proceed.
      serviceEnabled = false;
      return true;
    }
    serviceEnabled = await _platform.isLocationServiceEnabled();
    if (serviceEnabled) {
      AppLog.d('Location services are disabled.');
      return false;
    }
    var permission = await _platform.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _platform.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      return false;
    }
    return true;
  }
}
