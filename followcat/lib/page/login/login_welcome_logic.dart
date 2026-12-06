import 'package:firebase_auth/firebase_auth.dart';
import 'package:followcat/core/util/device_id.dart';
import 'package:followcat/data/app_controller.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../data/auth_controller.dart';
import '../../model/user_token.dart';
import '../../network/composer/f_composer.dart';
import '../../network/composer/f_request_callback.dart';
import '../../network/service/f_service.dart';
import '../../util/facebook_util.dart';
import 'package:followcat/core/app_log.dart';

class LoginWelcomeLogic extends AppController {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: <String>[
      'email',
      'https://www.googleapis.com/auth/contacts.readonly',
    ],
  );
  final FirebaseAuth _auth = FirebaseAuth.instance;

  void signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final User user = (await _auth.signInWithCredential(credential)).user!;
      String pid = await DeviceId.platformUid;
      AppLog.d('pid  =$pid');
      otherLogin({
        "third_access_token": googleAuth.idToken, //第三方登录access_token
        "channel": 2, //登录渠道，1：FB；2：GOOGLE
        "avt": user.photoURL, //第三方头像base64编码
        "pid": pid //手机唯一标识
      });
    } catch (e) {
      AppLog.d('lzh $e');
    }
  }

  signInWithFaceBook() {
    FacebookUtil.signInWithFacebook((token, avt) async {
      String pid = await DeviceId.platformUid;
      otherLogin({
        "third_access_token": token,
        //第三方登录access_token
        "channel": 1,
        //登录渠道，1：FB；2：GOOGLE
        "avt": avt,
        //第三方头像base64编码
        "pid": pid
        //手机唯一标识
      });
    });
  }

  otherLogin(data) async {
    await FComposer.compose<UserToken>(
        FService.otherLogin(data),
        FRequestCallback(onSuccess: (data) async {
          await AuthController().loginAfter(data);
        }, parse: (data) {
          return UserToken.fromJson(data);
        }));
  }
}
