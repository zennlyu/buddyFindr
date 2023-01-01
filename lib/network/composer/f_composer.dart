import 'dart:convert';

import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/util/f_util.dart';
import 'package:dio/dio.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'f_request_callback.dart';

abstract class FComposer {
  static Future<T> compose<T>(
      Future requestFuture, FRequestCallback<T> callback) async {
    Response response = await requestFuture.catchError((e) {
      if (e is DioError) {
        DioError dioError = e;
        if (callback.showNetworkErrorToast) {
          Map data = {};
          if (dioError.response != null &&
              dioError.response.data != null &&
              dioError.response.data is String) {
            // data = json.decode(dioError.response.data);
            data = {'message': dioError.response.data};
          } else {
            data = dioError.response?.data ?? {};
          }
          FTips.toast(data['message'],
              gravity: callback.centerToast
                  ? ToastGravity.CENTER
                  : ToastGravity.BOTTOM);
        }
      }
      print('error = $e');
      callback.onFailedCode?.call(-1, callback.networkErrorToast);
      return null;
    });
    print(
        'callback.isSuccessful(response) = ${callback.isSuccessful(response)}');

    if (callback.isSuccessful(response)) {
      T t;
      try {
        if (callback.specifiedDataToParse == null) {
          t = callback.parse(response.data);
        } else {
          t = callback.parse(callback.specifiedDataToParse(response));
        }
      } catch (e, s) {
        callback.onComplete?.call(false);
        return null;
      }
      callback.onComplete?.call(true);
      callback.onSuccess?.call(t);
      return t;
    } else {
      callback.onComplete?.call(false);
      FLoading.dismiss();
      return null;
    }
  }
}
