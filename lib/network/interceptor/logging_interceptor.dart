
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

//日志拦截器
class LogsInterceptors extends InterceptorsWrapper {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    print('-------------------------------------------------');
    print("- 请求url：${options.baseUrl}${options.path} 类型 ${options.method} -");
    print('- 请求头: ${options.headers.toString()} -');
    if (options.data != null) {
      print('- 请求参数data: ${options.data.toString()}  -');
    }
    if (options.queryParameters != null) {
      print('- 请求参数queryParameters: ${options.queryParameters.toString()} -');
    }
    super.onRequest(options, handler);
  }

  @override
  void onError(DioError err, ErrorInterceptorHandler handler) {
    Logger().d(err.response??"");
    super.onError(err, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    debugPrint('--- 返回的${response.requestOptions.baseUrl}${response.requestOptions.path} ----');
    Logger().d(response.data);
    super.onResponse(response, handler);
  }
}