// Regression guards for the P0 defects found in the round-1 audit. These are
// pure Dart tests: they exercise singleton construction, the compat shim's
// delegation (which used to recurse forever) and the token wire format without
// booting the Flutter engine.

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:followcat/data/app_ui_state.dart';
import 'package:followcat/data/breed_catalog.dart';
import 'package:followcat/data/auth_controller.dart';
import 'package:followcat/model/user_token.dart';
import 'package:followcat/util/firebase_util.dart';
import 'package:followcat/util/websocket_manager.dart';

class _CounterController extends GetxController {
  int value = 0;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('global singletons are constructed and stable', () {
    expect(identical(AuthController(), AuthController()), isTrue);
    expect(identical(BreedCatalog(), BreedCatalog()), isTrue);
    expect(identical(AppUiState(), AppUiState()), isTrue);
    expect(identical(WebSocketManager(), WebSocketManager()), isTrue);
    expect(
        identical(CollarWebSocketManager(), CollarWebSocketManager()), isTrue);
    expect(identical(FirebaseUtil(), FirebaseUtil()), isTrue);
  });

  test('Get facade delegates instead of recursing', () {
    final controller = _CounterController();
    expect(Get.put<_CounterController>(controller), same(controller));
    expect(Get.find<_CounterController>(), same(controller));
    Get.delete<_CounterController>();
    expect(() => Get.find<_CounterController>(), throwsA(isA<FlutterError>()));
  });

  test('UserToken reads and writes the contract wire names', () {
    final token = UserToken.fromJson(<String, dynamic>{
      'userid': '42',
      'access_token': 'a',
      'refresh_token': 'r',
    });
    expect(token.userid, '42');
    expect(token.accessToken, 'a');
    expect(token.refreshToken, 'r');
    expect(token.toJson()['access_token'], 'a');
    expect(token.toJson()['refresh_token'], 'r');

    // Sessions stored by older builds used camelCase.
    final legacy = UserToken.fromJson(<String, dynamic>{
      'accessToken': 'legacy-a',
      'refreshToken': 'legacy-r',
    });
    expect(legacy.accessToken, 'legacy-a');
    expect(legacy.refreshToken, 'legacy-r');
  });
}
