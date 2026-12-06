// ============================================================================
// location_service.dart — device location state and permissions
// ============================================================================
// Extracted from the former UserData god object so session state no longer
// owns geolocation. Login must not depend on location: permission is requested
// best-effort, and callers use the null-safe latitude/longitude getters.

import 'package:followcat/core/app_log.dart';
import 'package:followcat/core/config/demo_config.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  static final LocationService _instance = LocationService._();
  factory LocationService() => _instance;
  LocationService._();

  final GeolocatorPlatform _platform = GeolocatorPlatform.instance;
  Position? _currentPosition;
  bool locationEnabled = true;

  bool get hasPosition => _currentPosition != null;
  double get latitude => _currentPosition?.latitude ?? 0;
  double get longitude => _currentPosition?.longitude ?? 0;

  Future<void> getCurrentPosition() async {
    final androidSettings = AndroidSettings(
      accuracy: LocationAccuracy.low,
      distanceFilter: 100,
      forceLocationManager: true,
      timeLimit: const Duration(seconds: 4),
    );
    try {
      final last = await _platform.getLastKnownPosition();
      if (last != null) {
        _currentPosition = last;
        AppLog.d('last known position = ${last.latitude} ${last.longitude}');
      }
      final value =
          await _platform.getCurrentPosition(locationSettings: androidSettings);
      _currentPosition = value;
      AppLog.d('current position = ${value.latitude} ${value.longitude}');
    } catch (e) {
      AppLog.d('location unavailable: $e');
    }
  }

  Future<bool> ensurePermission() async {
    if (DemoConfig.enabled) {
      // Demo mode: pretend location is granted so the app can proceed.
      locationEnabled = false;
      return true;
    }
    locationEnabled = await _platform.isLocationServiceEnabled();
    if (!locationEnabled) {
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
