import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Debug-only request logger with secret redaction.
///
/// It used to print every request header (including Authorization and FC-Sign),
/// every request body (passwords, verification codes) and every response
/// payload in all build modes. Outside debug builds it now logs nothing.
class LogsInterceptors extends InterceptorsWrapper {
  static const Set<String> _sensitiveHeaders = {
    'authorization',
    'fc-sign',
    'cookie',
    'set-cookie',
  };

  static bool _isSensitiveKey(String key) {
    final k = key.toLowerCase();
    return k.contains('pwd') ||
        k.contains('password') ||
        k.contains('vcode') ||
        k.contains('token') ||
        k.contains('secret') ||
        k.contains('sign');
  }

  static Map<String, dynamic> _redactHeaders(Map<String, dynamic> headers) {
    final out = <String, dynamic>{};
    headers.forEach((key, value) {
      out[key] = _sensitiveHeaders.contains(key.toLowerCase()) ? '***' : value;
    });
    return out;
  }

  static dynamic _redactBody(dynamic data) {
    if (data is Map) {
      final out = <String, dynamic>{};
      data.forEach((key, value) {
        out['$key'] = _isSensitiveKey('$key') ? '***' : value;
      });
      return out;
    }
    return data;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('[api] ${options.method} ${options.baseUrl}${options.path}');
      debugPrint('[api] headers: ${_redactHeaders(options.headers)}');
      if (options.data != null) {
        debugPrint('[api] body: ${_redactBody(options.data)}');
      }
    }
    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      Logger().d('${err.requestOptions.method} ${err.requestOptions.path} -> '
          '${err.response?.statusCode ?? err.type.name}');
    }
    super.onError(err, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('[api] ${response.statusCode} '
          '${response.requestOptions.method} ${response.requestOptions.path}');
    }
    super.onResponse(response, handler);
  }
}
