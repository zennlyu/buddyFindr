import 'package:followcat/network/client/f_http_client.dart';
import 'package:followcat/network/interface/network_config.dart';
import 'package:followcat/network/interceptor/api_interceptors.dart';
import 'package:dio/dio.dart';

import 'f_service_config.dart';

class FServiceClient extends FHttpClient {
  Set<String> ignoredPathSet = Set();
  // Eager singleton. (Was a never-assigned `late final`, which threw
  // LateInitializationError on the first FService call — blocking startup.)
  static final FServiceClient instance = FServiceClient._();

  factory FServiceClient() {
    return instance;
  }

  FServiceClient._() : super();

  @override
  List<Interceptor> get interceptors => [
        SignInterceptor(),
        AuthInterceptor(dio),
      ];

  @override
  NetworkConfig get networkConfig => FServiceConfig();
}
