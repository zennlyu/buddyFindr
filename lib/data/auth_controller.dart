import 'dart:convert';

import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/model/conf_info.dart';
import 'package:followcat/model/user_info.dart';
import 'package:followcat/model/user_token.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';
import 'package:followcat/util/websocket_manager.dart';
import 'package:followcat/core/util/device_id.dart';
import 'package:followcat/compat/getx_shim.dart';

import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/session_store.dart';
import 'package:followcat/data/location_service.dart';
import 'package:followcat/data/pet_store.dart';

// Authentication orchestration (login/logout/refresh). Domain state lives in
// SessionStore/PetStore/SocialStore/LocationService.
class AuthController {
  static final AuthController _instance = AuthController._();
  //登出
  logout({bool jumpController = true}) async {
    await StorageManager.sharedPreferences.setBool(FStorageKey.hasLogin, false);
    WebSocketManager().disconnect(out: true);
    CollarWebSocketManager().disconnect(out: true);
    // Clear the session so AuthInterceptor stops attaching the bearer token.
    SessionStore().userToken = UserToken();
    if (jumpController) FRoute.offAll(FRoute.login);
  }

  //登陆成功操作 刷也会使用，没跳转逻辑
  loginSuccess(UserToken token) async {
    SessionStore().userToken = token;
    if (FUtil.isEmptyString(SessionStore().userToken.accessToken!)) {
      AppLog.d('token missing');
      return;
    }
    // Location is a best-effort enrichment; it must never block login.
    await LocationService().ensurePermission();
    FLoading.show();
    await LocationService().getCurrentPosition();
    //存储token数据
    StorageManager.sharedPreferences
        .setString(FStorageKey.accessToken, json.encode(token.toJson()));
    //获取用户数据
    SessionStore().userInfo = await FComposer.compose<UserInfo>(
            FService.userInfo(), FRequestCallback(parse: (data) {
          return UserInfo.fromJson(data);
        })) ??
        UserInfo();
    //获取我的猫列表与项圈
    await PetStore().loadPets();
    await PetStore().loadCollars();

    //获取用户配置
    SessionStore().confInfo = await FComposer.compose<ConfInfo>(
            FService.getConf(), FRequestCallback(parse: (data) {
          return ConfInfo.fromJson(data);
        })) ??
        ConfInfo();

    await WebSocketManager().connect();
    await CollarWebSocketManager().connect();

    FLoading.dismiss();
  }

  //注册账号 存储Token
  registerAccount(UserToken token) {
    SessionStore().userToken = token;
  }

  //登陆成功后 加跳转逻辑
  loginAfter(UserToken token) async {
    await loginSuccess(token);
    if (!LocationService().locationEnabled) {
      // Non-blocking: the user can still use the app; map features will ask
      // again when they actually need a position.
      FTips.toast('Please turn on the mobile location service'.tr);
    }
    if (FUtil.isEmptyString(SessionStore().userInfo.email ?? '')) {
      // FRoute.offAndToNamed(FRoute.bindEmail);
      return;
    } else if (SessionStore().userInfo.hasPwd != true) {
      FRoute.push(FRoute.createAccountSetPwdPage);
      return;
    } else {
      StorageManager.sharedPreferences.setBool(FStorageKey.hasLogin, true);
    }

    if (FUtil.isEmptyList(PetStore().petInfoList)) {
      FRoute.offAndToNamed(FRoute.catRegister);
    } else {
      FRoute.offAndToNamed(FRoute.home);
    }
  }

  getToken() async {
    String tokenString =
        StorageManager.sharedPreferences.getString(FStorageKey.accessToken) ??
            '';
    SessionStore().isLogin =
        StorageManager.sharedPreferences.getBool(FStorageKey.hasLogin) ?? false;

    if (SessionStore().isLogin) {
      SessionStore().userToken = UserToken.fromJson(json.decode(tokenString));

      /// 获取手机的UUID
      String uuid = await DeviceId.platformUid;
      String version = await DeviceId.platformVersionCode;
      try {
        await FComposer.compose(
            FService.refresh({
              'client_ver': version,
              'pid': uuid,
              'userid': SessionStore().userToken.userid,
              'refresh_token': SessionStore().userToken.refreshToken
            }),
            FRequestCallback(onSuccess: (data) async {
              SessionStore().userToken.refreshToken = data['refreshToken'];
              SessionStore().userToken.accessToken = data['accessToken'];
              await loginAfter(SessionStore().userToken);
            }, parse: (data) {
              return data;
            }, onComplete: (s) {
              if (s) {
                StorageManager.sharedPreferences
                    .remove(FStorageKey.accessToken);

                StorageManager.sharedPreferences.remove(FStorageKey.hasLogin);
                FRoute.push(FRoute.login);
              }
            }));
      } catch (e) {
        StorageManager.sharedPreferences.remove(FStorageKey.accessToken);
        StorageManager.sharedPreferences.remove(FStorageKey.hasLogin);
        FRoute.push(FRoute.login);
      }
    }
  }

  factory AuthController() {
    return _instance;
  }

  AuthController._() : super();
}
