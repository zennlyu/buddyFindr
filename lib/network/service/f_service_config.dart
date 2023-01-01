import 'package:followcat/network/interface/network_config.dart';
import 'package:dio/dio.dart';

class FServiceConfig extends NetworkConfig {
  static String host = '139.159.243.184';
  // '16.163.107.70';
  //'api.followcat.me';
  @override
  String get baseUrl => 'http://$host';
  @override
  int get connectTimeout => 5000;

  @override
  int get receiveTimeout => 5000;

  @override
  ResponseType get responseType => ResponseType.json;

  @override
  int get sendTimeout => 5000;
}
