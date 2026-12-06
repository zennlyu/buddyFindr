// ============================================================================
// session_store.dart — signed-in user, token and app configuration
// ============================================================================
// Extracted from the former UserData god object. Owns the session-scoped objects only; login/logout
// orchestration now lives in AuthController (it coordinates pets, collars, config,
// websockets and location).

import 'package:followcat/model/conf_info.dart';
import 'package:followcat/model/user_info.dart';
import 'package:followcat/model/user_token.dart';

class SessionStore {
  static final SessionStore _instance = SessionStore._();
  factory SessionStore() => _instance;
  SessionStore._();

  bool isLogin = false;
  late UserToken userToken;
  UserInfo userInfo = UserInfo();
  ConfInfo confInfo = ConfInfo();

  void setConfInfo(ConfInfo value) => confInfo = value;
}
