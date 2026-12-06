import 'package:followcat/core/config/demo_config.dart';
import 'package:followcat/network/interceptor/logging_interceptor.dart';
import 'package:followcat/network/interface/network_config.dart';
import 'package:followcat/network/mock/demo_mock.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

abstract class FHttpClient {
  Dio _dio = Dio();

  FHttpClient() {
    BaseOptions options = BaseOptions(
      baseUrl: networkConfig.baseUrl,
      connectTimeout: Duration(milliseconds: networkConfig.connectTimeout),
      receiveTimeout: Duration(milliseconds: networkConfig.receiveTimeout),
      sendTimeout: Duration(milliseconds: networkConfig.sendTimeout),
      responseType: networkConfig.responseType,
    );
    _dio = Dio();
    _dio.options = options;
//    (_dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate = (client) {
//      // config the http client
//      client.findProxy = (uri) {
//        //proxy all request to localhost:8888
//        return "PROXY 192.168.5.199:8888";
//      };
//      // you can also create a HttpClient to dio
//      // return HttpClient();
//    };
    _dio.interceptors.add(LogsInterceptors());
    _dio.interceptors.addAll(interceptors);
    // Demo mode: intercept every request with canned StandardResponse data so
    // the app runs with no backend / keys / Firebase.
    if (DemoConfig.enabled) {
      _dio.httpClientAdapter = const DemoAdapter();
    }
  }

  Dio get dio {
    return _dio;
  }

  @protected
  List<Interceptor> get interceptors;

  @protected
  NetworkConfig get networkConfig;
}
