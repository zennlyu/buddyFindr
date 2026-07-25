import 'package:followcat/network/client/f_http_client.dart';
import 'package:followcat/network/interface/network_config.dart';
import 'package:dio/dio.dart';

import 'f_service_config.dart';

class FServiceClient extends FHttpClient {
  Set<String> ignoredPathSet = Set();
  static FServiceClient instance;

  factory FServiceClient() {
    return instance;
  }

  FServiceClient._() : super();

  @override
  List<Interceptor> get interceptors => [];

  @override
  NetworkConfig get networkConfig => FServiceConfig();
}
