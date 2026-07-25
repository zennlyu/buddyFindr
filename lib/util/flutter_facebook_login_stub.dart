// Stub for removed flutter_facebook_login package.
// Real implementation will use flutter_facebook_auth in P2 (dependency modernization).
// This stub allows compilation without the deprecated package.

enum FacebookLoginStatus {
  loggedIn,
  cancelledByUser,
  error,
}

class FacebookAccessToken {
  final String token;
  final String userId;

  FacebookAccessToken({required this.token, required this.userId});
}

class FacebookLoginResult {
  final FacebookLoginStatus status;
  final FacebookAccessToken? accessToken;
  final String? errorMessage;

  FacebookLoginResult({
    required this.status,
    this.accessToken,
    this.errorMessage,
  });
}

class FacebookLogin {
  Future<FacebookLoginResult> logIn(List<String> permissions) async {
    // Stub: Facebook login not yet implemented (P2 dependency modernization).
    return FacebookLoginResult(
      status: FacebookLoginStatus.error,
      errorMessage: 'Facebook login not implemented. Coming in P2.',
    );
  }
}
