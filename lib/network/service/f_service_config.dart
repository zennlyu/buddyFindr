import 'package:followcat/network/interface/network_config.dart';
import 'package:dio/dio.dart';

class FServiceConfig extends NetworkConfig {
  // Build-time overrides (e.g. flutter run --dart-define=API_BASE_URL=1.2.3.4
  // --dart-define=API_USE_HTTPS=true). Falls back to the dev server otherwise.
  static const String _envHost =
      String.fromEnvironment('API_BASE_URL', defaultValue: '');
  static const bool useHttps =
      bool.fromEnvironment('API_USE_HTTPS', defaultValue: false);

  static String host =
      _envHost.isNotEmpty ? _envHost : '139.159.243.184';
  // '16.163.107.70';
  //'api.followcat.me';
  @override
  String get baseUrl => useHttps ? 'https://$host' : 'http://$host';
  @override
  int get connectTimeout => 5000;

  @override
  int get receiveTimeout => 5000;

  @override
  ResponseType get responseType => ResponseType.json;

  @override
  int get sendTimeout => 5000;
}
