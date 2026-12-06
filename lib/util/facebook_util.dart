import 'dart:convert';

import 'package:followcat/base_widget/f_tips.dart';
import 'package:dio/dio.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:logger/logger.dart';
import 'package:followcat/core/app_log.dart';

class FacebookUtil {
  static Future<Null> signInWithFacebook(Function onResult) async {
    final LoginResult result = await FacebookAuth.instance.login(
      permissions: ['email'],
    );

    switch (result.status) {
      case LoginStatus.success:
        final AccessToken? accessToken = result.accessToken;
        final token = accessToken?.token ?? '';
        AppLog.d('Facebook login success: userId = ${accessToken?.userId}');
        FLoading.show();
        final graphResponse = await Dio().get(
            'https://graph.facebook.com/v2.12/me?fields=name,first_name,last_name,picture,email&access_token=$token');
        final profile = json.decode(graphResponse.data);
        FLoading.dismiss();
        onResult(token, profile['picture']['data']['url']);
        Logger().i(profile);
        break;
      case LoginStatus.cancelled:
        AppLog.d('Facebook: cancelled');
        break;
      case LoginStatus.failed:
        AppLog.d('Facebook: ${result.message}');
        break;
      case LoginStatus.operationInProgress:
        AppLog.d('Facebook: operation in progress');
        break;
    }
  }
}
