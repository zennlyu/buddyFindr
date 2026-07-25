import 'dart:convert';

import 'package:followcat/base_widget/f_tips.dart';
import 'package:dio/dio.dart';
import 'package:followcat/util/flutter_facebook_login_stub.dart';
import 'package:logger/logger.dart';

class FacebookUtil {
  static Future<Null> signInWithFacebook(Function onResult) async {
    var facebookLogin = new FacebookLogin();
    var result = await facebookLogin.logIn(['email']);

    switch (result.status) {
      case FacebookLoginStatus.loggedIn:
        final token = result.accessToken?.token ?? '';
        print('result.accessToken.userId = ${result.accessToken?.userId}');
        FLoading.show();
        final graphResponse = await Dio().get(
            'https://graph.facebook.com/v2.12/me?fields=name,first_name,last_name,picture,email&access_token=$token');
        final profile = json.decode(graphResponse.data);
        FLoading.dismiss();
        onResult(token, profile['picture']['data']['url']);
        Logger().i(profile);
        break;
      case FacebookLoginStatus.cancelledByUser:
        print('Facebook: cancelledByUser');
        break;
      case FacebookLoginStatus.error:
        print('Facebook: ${result.errorMessage}');
        break;
    }
  }
}