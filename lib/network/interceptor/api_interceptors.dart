// ============================================================================
// api_interceptors.dart — request signing + auth/refresh interceptors
// ============================================================================
// SignInterceptor  : attaches the FC-Sign header (HMAC-MD5) to every request,
//                    computed per-request over the actual query/body params.
// AuthInterceptor  : attaches `Authorization: Bearer <accessToken>` from the
//                    live SessionStore token, and transparently refreshes + retries
//                    on HTTP 401 using the /v1/refresh endpoint.
// ============================================================================

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:followcat/core/util/device_id.dart';
import 'package:followcat/core/util/fc_sign.dart';
import 'package:followcat/model/user_token.dart';
import 'package:followcat/network/service/api_paths.dart';
import 'package:followcat/data/session_store.dart';
import 'package:followcat/data/auth_controller.dart';

/// Signs every request with the FC-Sign header (replaces the old global-header
/// mutation in FService.addSign, which was racy under concurrent requests).
class SignInterceptor extends InterceptorsWrapper {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final Map<String, dynamic> params = options.method.toUpperCase() == 'GET'
        ? Map<String, dynamic>.from(options.queryParameters)
        : (options.data is Map
            ? Map<String, dynamic>.from(options.data)
            : <String, dynamic>{});
    if (params.isNotEmpty) {
      options.headers['FC-Sign'] = fcSign(params);
    }
    handler.next(options);
  }
}

/// Attaches the bearer token and auto-refreshes on 401.
class AuthInterceptor extends InterceptorsWrapper {
  final Dio dio;

  AuthInterceptor(this.dio);

  bool _refreshing = false;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = SessionStore().userToken.accessToken;
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
      DioException err, ErrorInterceptorHandler handler) async {
    final status = err.response?.statusCode;
    if (status == 401 && !_refreshing && _canRefresh()) {
      _refreshing = true;
      try {
        final success = await _doRefresh();
        if (success) {
          final opts = err.requestOptions;
          final token = SessionStore().userToken.accessToken;
          if (token != null && token.isNotEmpty) {
            opts.headers['Authorization'] = 'Bearer $token';
          }
          try {
            final resp = await dio.fetch(opts);
            handler.resolve(resp);
            return;
          } on DioException catch (retryErr) {
            handler.next(retryErr);
            return;
          }
        }
      } finally {
        _refreshing = false;
      }
    }
    handler.next(err);
  }

  bool _canRefresh() {
    final ud = SessionStore();
    return ud.userToken.refreshToken != null &&
        ud.userToken.refreshToken!.isNotEmpty &&
        ud.userToken.userid != null;
  }

  Future<bool> _doRefresh() async {
    final ud = SessionStore();
    final refreshToken = ud.userToken.refreshToken!;
    final userid = ud.userToken.userid!;
    try {
      final version = await DeviceId.platformVersionCode;
      final pid = await DeviceId.platformUid;
      final resp = await dio.post(
        ApiPaths.refresh,
        data: {
          'userid': userid,
          'refresh_token': refreshToken,
          'pid': pid,
          'client_ver': version,
        },
      );
      final env = resp.data;
      if (env is Map && env['code'] == 0 && env['data'] is Map) {
        final d = env['data'] as Map;
        final updated = UserToken(
          userid: userid,
          accessToken: (d['access_token'] ?? d['accessToken']) as String?,
          refreshToken: (d['refresh_token'] ?? d['refreshToken']) as String? ??
              refreshToken,
        );
        await AuthController().loginAfter(updated);
        return true;
      }
    } on DioException {
      // fall through to failure
    } catch (_) {
      // ignore
    }
    return false;
  }
}
