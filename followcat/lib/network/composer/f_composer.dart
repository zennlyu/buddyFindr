import 'package:dio/dio.dart';

import 'f_request_callback.dart';

/// Single entry point for JSON requests: unwraps the backend
/// `StandardResponse` envelope and returns the parsed `data` payload, or null
/// on any failure. Failures never throw to the caller.
abstract class FComposer {
  static String defaultNetworkErrorToast =
      'Network connection failed. Please check your network and try again.';

  /// Injected by the app shell (main.dart) so the transport layer never imports
  /// widgets. Defaults to no-op for tests.
  static void Function(String message)? onError;
  static void Function()? onLoadingDismiss;

  static Future<T?> compose<T>(
      Future requestFuture, FRequestCallback<T> callback) async {
    try {
      final response = await requestFuture;
      return _handleResponse(response, callback);
    } on DioException catch (e) {
      _handleDioError(e, callback);
      return null;
    } catch (_) {
      _showError(callback, defaultNetworkErrorToast);
      callback.onComplete?.call(false);
      return null;
    }
  }

  static T? _handleResponse<T>(
      Response response, FRequestCallback<T> callback) {
    final envelope = response.data;
    final isEnvelope = envelope is Map && envelope['code'] is int;
    final successful =
        response.statusCode == 200 && (!isEnvelope || envelope['code'] == 0);

    if (!successful) {
      final String message = isEnvelope && envelope['message'] is String
          ? envelope['message'] as String
          : defaultNetworkErrorToast;
      _showError(callback, message);
      callback.onComplete?.call(false);
      onLoadingDismiss?.call();
      return null;
    }

    final payload = isEnvelope && envelope.containsKey('data')
        ? envelope['data']
        : envelope;
    try {
      final parsed = callback.parse(payload);
      callback.onComplete?.call(true);
      callback.onSuccess?.call(parsed);
      return parsed;
    } catch (_) {
      callback.onComplete?.call(false);
      return null;
    }
  }

  static void _handleDioError(DioException e, FRequestCallback callback) {
    final data = e.response?.data;
    final String message = data is Map && data['message'] is String
        ? data['message'] as String
        : defaultNetworkErrorToast;
    _showError(callback, message);
    callback.onComplete?.call(false);
  }

  static void _showError(FRequestCallback callback, String message) {
    if (callback.showNetworkErrorToast) {
      onError?.call(message);
    }
  }
}
