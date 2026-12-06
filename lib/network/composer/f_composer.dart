import 'package:followcat/base_widget/f_tips.dart';
import 'package:dio/dio.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'f_request_callback.dart';

abstract class FComposer {
  /// Unwraps the Go backend `StandardResponse` envelope ({code, message, data})
  /// and dispatches to the callback. On success, [FRequestCallback.parse]
  /// receives the inner `data` payload. On failure (HTTP error or business
  /// code != 0) the server's `message` is surfaced via [FRequestCallback.onFailedCode].
  static Future<T> compose<T>(
      Future requestFuture, FRequestCallback<T> callback) async {
    Response? response;
    try {
      response = await requestFuture;
    } on DioException catch (e) {
      _handleDioError(e, callback);
      return null as T;
    } catch (e) {
      print('error = $e');
      callback.onFailedCode?.call(-1, callback.networkErrorToast);
      return null as T;
    }

    if (response == null) {
      callback.onFailedCode?.call(-1, callback.networkErrorToast);
      return null as T;
    }

    if (callback.isSuccessful(response)) {
      final envelope = response.data;
      final dynamic payload = (envelope is Map && envelope.containsKey('data'))
          ? envelope['data']
          : envelope;
      T t;
      try {
        t = callback.parse(payload);
      } catch (e) {
        print('parse error = $e');
        callback.onComplete?.call(false);
        return null as T;
      }
      callback.onComplete?.call(true);
      callback.onSuccess?.call(t);
      return t;
    } else {
      int code = response.statusCode ?? -1;
      String message = callback.networkErrorToast;
      final envelope = response.data;
      if (envelope is Map) {
        if (envelope['code'] is int) code = envelope['code'] as int;
        if (envelope['message'] is String) message = envelope['message'] as String;
      }
      if (callback.showNetworkErrorToast) {
        FTips.toast(message,
            gravity: callback.centerToast
                ? ToastGravity.CENTER
                : ToastGravity.BOTTOM);
      }
      callback.onFailedCode?.call(code, message);
      callback.onComplete?.call(false);
      FLoading.dismiss();
      return null as T;
    }
  }

  static void _handleDioError(DioException e, FRequestCallback callback) {
    print('error = $e');
    int code = e.response?.statusCode ?? -1;
    String message = callback.networkErrorToast;
    final data = e.response?.data;
    if (data is Map) {
      if (data['code'] is int) code = data['code'] as int;
      if (data['message'] is String) message = data['message'] as String;
    }
    if (callback.showNetworkErrorToast) {
      FTips.toast(message,
          gravity: callback.centerToast
              ? ToastGravity.CENTER
              : ToastGravity.BOTTOM);
    }
    callback.onFailedCode?.call(code, message);
  }
}
