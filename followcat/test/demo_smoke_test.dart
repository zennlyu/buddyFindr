// ============================================================================
// Demo-mode smoke test
// ============================================================================
// Verifies the keyless, service-free demo path the app relies on:
//   - DemoConfig is ON by default (no SIGN_SECRET / DEMO_MODE dart-define),
//     so the app boots WITHOUT Firebase, secrets, geolocation or a backend.
//   - DemoMock returns correctly-shaped canned payloads per endpoint.
//   - DemoAdapter wraps every payload in the Go StandardResponse envelope
//     {code,message,data}, so the real FComposer -> FRequestCallback.parse
//     pipeline runs unmodified against no server.
// Runs fully offline; safe for CI.
// ============================================================================

import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:followcat/core/config/demo_config.dart';
import 'package:followcat/network/mock/demo_mock.dart';

void main() {
  group('Demo mode smoke test', () {
    test('DemoConfig is enabled by default (keyless boot)', () {
      // In CI / `flutter test` no --dart-define is passed, so demo mode MUST
      // be ON. This guarantees the app runs offline without Firebase/secrets.
      expect(DemoConfig.enabled, isTrue);
    });

    test('DemoMock returns correctly-shaped payloads', () {
      // breeds -> map with cat/dog lists
      final breeds = DemoMock.respond('/v1/breeds');
      expect(breeds, isA<Map>());
      expect((breeds as Map)['cat'], isA<List>());
      expect((breeds)['dog'], isA<List>());

      // auth -> token map
      final login = DemoMock.respond('/v1/login');
      expect(login, isA<Map>());
      expect((login as Map)['accessToken'], isNotNull);
      expect((login)['refreshToken'], isNotNull);

      // list endpoints -> {'list': []}
      final pets = DemoMock.respond('/v1/pets/1001');
      expect(pets, isA<Map>());
      expect((pets as Map)['list'], <Object>[]);

      // simple collections -> []
      expect(DemoMock.respond('/v1/zones'), <Object>[]);

      // unknown path -> empty map fallback
      expect(DemoMock.respond('/v1/does-not-exist'), <String, dynamic>{});
    });

    test('DemoAdapter wraps payloads in a StandardResponse envelope', () async {
      const adapter = DemoAdapter();
      final options = RequestOptions(path: '/v1/breeds');
      final res = await adapter.fetch(
        options,
        const Stream<Uint8List>.empty(),
        null,
      );

      expect(res.statusCode, 200);
      final body = await utf8.decoder.bind(res.stream).join();
      final decoded = jsonDecode(body) as Map<String, dynamic>;

      // Matches the Go backend envelope the app's FComposer unwraps.
      expect(decoded['code'], 0);
      expect(decoded['message'], 'ok');
      expect(decoded['data'], isNotNull);
      expect(decoded['data']['cat'], isA<List>());

      adapter.close(force: true);
    });
  });
}
