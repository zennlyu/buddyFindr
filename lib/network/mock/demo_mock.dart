// ============================================================================
// DemoMock + DemoAdapter — offline backend simulation for demo mode
// ============================================================================
// DemoAdapter implements dio's HttpClientAdapter and answers every request
// with a canned Go-backend StandardResponse envelope {code,message,data},
// so the full network/parse pipeline (FComposer -> FRequestCallback.parse)
// runs unmodified. The inner `data` payload is shaped to match what each
// endpoint's parse callback expects (BreedInfo.fromJson, UserToken.fromJson,
// UserInfo.fromJson, X.listFromJson(data['list']), ...).
// ============================================================================

import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Demo user id returned by the mock /v1/login endpoint. All other demo
/// paths are keyed off this value.
const String _demoUserId = '1001';

class DemoMock {
  DemoMock._();

  /// Returns the inner `data` payload for [path] (the value passed to
  /// FRequestCallback.parse). Falls back to an empty map for unknown paths;
  /// list endpoints return {'list': []} to match `X.listFromJson(data['list'])`.
  static dynamic respond(String path) {
    final p = path.split('?').first;

    switch (p) {
      // ---- startup ----
      case '/v1/breeds':
        return {
          'cat': [
            {'id': 1, 'breed': 'British Shorthair'},
            {'id': 2, 'breed': 'American Shorthair'},
            {'id': 3, 'breed': 'Ragdoll'},
            {'id': 4, 'breed': 'Siamese'},
          ],
          'dog': [
            {'id': 101, 'breed': 'Corgi'},
            {'id': 102, 'breed': 'Shiba Inu'},
            {'id': 103, 'breed': 'Golden Retriever'},
          ],
        };

      // ---- auth ----
      case '/v1/login':
      case '/v1/login/vcode':
      case '/v1/third_login':
      case '/v1/refresh':
        return {
          'userid': _demoUserId,
          'accessToken': 'demo-access-token',
          'refreshToken': 'demo-refresh-token',
        };

      case '/v1/user/$_demoUserId':
        return {
          'userid': _demoUserId,
          'name': 'Demo Cat',
          'user': 'democat',
          'avt': '',
          'phone': '',
          'email': 'demo@followcat.app',
          'birthday': '2022-06-01',
          'hasPwd': true,
        };

      // ---- list endpoints (parse via X.listFromJson(data['list'])) ----
      case '/v1/pets/$_demoUserId':
      case '/v1/collars/$_demoUserId':
      case '/v1/following/$_demoUserId':
      case '/v1/follower/$_demoUserId':
      case '/v1/push_msg/$_demoUserId':
        return {'list': []};

      case '/v1/conf/$_demoUserId':
        return {};

      // ---- simple collections ----
      case '/v1/zones':
      case '/v1/avatars':
      case '/v1/lost_pets':
        return [];

      default:
        return {};
    }
  }
}

/// dio HttpClientAdapter that answers every request from [DemoMock].
class DemoAdapter implements HttpClientAdapter {
  const DemoAdapter();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future? cancelFuture,
  ) async {
    final data = DemoMock.respond(options.path);
    final envelope = <String, dynamic>{
      'code': 0,
      'message': 'ok',
      'data': data,
    };
    return ResponseBody.fromString(
      jsonEncode(envelope),
      200,
      headers: {
        'content-type': ['application/json']
      },
      statusMessage: 'OK',
    );
  }

  @override
  void close({bool force = false}) {}
}
