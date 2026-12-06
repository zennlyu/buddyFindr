import 'dart:convert';

import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/base_widget/tip_dialog/tip_dialog.dart';
import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/model/conf_info.dart';
import 'package:followcat/model/pet_info.dart';
import 'package:followcat/model/user_info.dart';
import 'package:followcat/model/user_token.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';
import 'package:followcat/util/websocket_manager.dart';
import 'package:followcat/core/util/device_id.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:followcat/core/config/demo_config.dart';
import 'package:followcat/core/event_bus.dart';

import 'package:geolocator/geolocator.dart';

import '../model/lost_pet_gps_info.dart';
import '../model/user_pet.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/app_ui_state.dart';

//全局数据 使用方式 UserData().
class UserData {
  static final UserData _instance = UserData._();
  List<PetInfo> petInfoList = []; //用户名下猫列表
  List<CollarInfo> collarList = []; //用户名下项圈数据
  List<String> followingList = []; //用户名下关注
  List<String> collectionLostPetInfo = []; //用户名下收藏丢失信息
  bool isLogin = false; //是否登陆
  late UserToken userToken; //用户登陆后token相关数
  UserInfo userInfo = UserInfo(); //登陆用户数据
  late PetInfo defaultPetInfo; //默认猫数据
  late CollarInfo defaultCollarInfo; //默认猫项圈
  List<PetInfo> get notCollarPetInfoList => petInfoList
      .where((element) => !(collarList.map((e) => e.petId).toList() ?? [])
          .contains(element.petId))
      .toList();
  List<PetInfo> get CollarPetInfoList => petInfoList
      .where((element) => (collarList.map((e) => e.petId).toList() ?? [])
          .contains(element.petId))
      .toList();

  List<PetInfo> get removeDefaultList =>
      petInfoList
          .where((element) => element.petId != defaultPetInfo.petId)
          .toList() ??
      [];

  static const int catNum = 6;
  late Position currentPosition;
  ConfInfo confInfo = ConfInfo();
  bool serviceEnabled = true;

  bool isNotCollarPet(petId) {
    List notCollarPetList = notCollarPetInfoList.map((e) => e.petId).toList();
    return notCollarPetList.contains(petId);
  }

  //登出
  logout({bool jumpController = true}) async {
    await StorageManager.sharedPreferences.setBool(FStorageKey.hasLogin, false);
    var isLoginStatus =
        StorageManager.sharedPreferences.getBool(FStorageKey.hasLogin);
    WebSocketManager().disconnect(out: true);
    CollarWebSocketManager().disconnect(out: true);
    // Clear the session so AuthInterceptor stops attaching the bearer token.
    userToken = UserToken();
    if (jumpController) FRoute.offAll(FRoute.login);
  }

  //登陆成功操作 刷也会使用，没跳转逻辑
  loginSuccess(UserToken token) async {
    userToken = token;
    if (FUtil.isEmptyString(userToken.accessToken!)) {
      AppLog.d('token缺失');
      return;
    }
    bool handlePermission = await _handlePermission();
    if (handlePermission == false) {
      return;
    }
    FLoading.show();
    await getCurrentPosition();
    //存储token数据
    StorageManager.sharedPreferences
        .setString(FStorageKey.accessToken, json.encode(token.toJson()));
    //获取用户数据
    userInfo = await FComposer.compose<UserInfo>(FService.userInfo(),
            FRequestCallback(parse: (data) {
          return UserInfo.fromJson(data);
        })) ??
        UserInfo();
    //获取我的猫列表
    await updatePetInfoList();
    //获取我的猫项圈数据
    await userCollars();

    //获取用户配置
    confInfo = await FComposer.compose<ConfInfo>(FService.getConf(),
            FRequestCallback(parse: (data) {
          return ConfInfo.fromJson(data);
        })) ??
        ConfInfo();

    await WebSocketManager().connect();
    await CollarWebSocketManager().connect();

    _geolocatorPlatform.isLocationServiceEnabled();
    FLoading.dismiss();
  }

  //注册账号 存储Token
  registerAccount(UserToken token) {
    userToken = token;
  }

  //登陆成功后 加跳转逻辑
  loginAfter(UserToken token) async {
    await loginSuccess(token);
    if (serviceEnabled) {
      Get.dialog(TipDialog('Please turn on the mobile location service'.tr));
    } else {
      if (FUtil.isEmptyString(UserData().userInfo.email ?? '')) {
        // FRoute.offAndToNamed(FRoute.bindEmail);
        return;
      } else if (UserData().userInfo.hasPwd != true) {
        FRoute.push(FRoute.createAccountSetPwdPage);
        return;
      } else {
        StorageManager.sharedPreferences.setBool(FStorageKey.hasLogin, true);
      }

      if (FUtil.isEmptyList(UserData().petInfoList)) {
        FRoute.offAndToNamed(FRoute.catRegister);
      } else {
        FRoute.offAndToNamed(FRoute.home);
      }
    }
  }

  setConfInfo(ConfInfo v) {
    AppLog.d('confInfo = ${confInfo.toJson()}');
    confInfo = v;
  }

  getFollowList(petId) async {
    List<UserPet> followList = await FComposer.compose<List<UserPet>>(
            FService.followList(petId: petId), FRequestCallback(parse: (data) {
          return UserPet.listFromJson(data['list']);
        })) ??
        [];
    followingList = followList.map((e) => e.petId ?? '').toList();
  }

  getUserLostSaveList() async {
    List<LostPetGpsInfo> lostPet =
        await FComposer.compose<List<LostPetGpsInfo>>(
                FService.getLostCollection(), FRequestCallback(parse: (data) {
              return LostPetGpsInfo.listFromJson(data['list']);
            })) ??
            [];
    collectionLostPetInfo = lostPet.map((e) => e.petId ?? '').toList();
  }

  //初始化默认猫
  void initDefaultPetInfo() {
    //获取本地存储的默认猫
    String defaultCat = StorageManager.sharedPreferences
            .getString(FStorageKey.defaultCat + (userInfo.userid ?? '')) ??
        '';

    //已设置过猫
    defaultPetInfo = PetInfo.fromJson(json.decode(defaultCat));
    //默认项圈
    defaultCollarInfo = collarList.firstWhere(
        (element) => element.petId == defaultPetInfo.petId,
        orElse: () => CollarInfo());
    StorageManager.sharedPreferences.setString(
        FStorageKey.defaultCat + (userInfo.userid ?? ''),
        json.encode(defaultPetInfo.toJson()));

    AppLog.d('defaultPetInfo  = ${defaultPetInfo.toJson()}');
    getFollowList(defaultPetInfo.petId);
    getUserLostSaveList();
  }

  //获取默认猫项圈 和默认猫
  void initDefaultCollarInfo() {
    //先获取默认线圈
    if (FUtil.isEmptyList(collarList)) {
      defaultCollarInfo = null!;
    } else {
      defaultCollarInfo = collarList[0];
    }
    if (FUtil.isNotEmptyList(petInfoList)) {
      //通过默认线圈获取默认猫
      defaultPetInfo = petInfoList.firstWhere(
          (element) => element.petId == defaultCollarInfo.petId,
          orElse: () => PetInfo());
    }
  }

  //切换默认猫
  void setDefaultPetInfo(PetInfo petInfo) {
    WebSocketManager().send({});
    AppLog.d('petId = ${petInfo.petId} collarList = ${collarList.length}');
    CollarInfo collarInfo = collarList.firstWhere(
        (element) => element.petId == petInfo.petId,
        orElse: () => CollarInfo());
    defaultCollarInfo = collarInfo;
    AppLog.d('defaultCollarInfo = $defaultCollarInfo');
    defaultPetInfo = petInfo;
    //存储默认猫
    StorageManager.sharedPreferences.setString(
        FStorageKey.defaultCat + userInfo.userid!,
        json.encode(petInfo.toJson()));

    eventBus.fire(UpdateDefaultPetEvent());
    AppUiState().needRefresh();

    getFollowList(petInfo.petId);
    getUserLostSaveList();
  }

  //获取我的猫项圈数据
  userCollars() async {
    collarList = await FComposer.compose<List<CollarInfo>>(
            FService.userCollars(), FRequestCallback(parse: (data) {
          return CollarInfo.listFromJson(data['list']);
        })) ??
        [];

    initDefaultPetInfo();
    AppLog.d('collarList = ${collarList.length}');
  }

  updateCollars({CollarInfo? deleteC}) async {
    //更新项圈数据
    await userCollars();
    //发送通知更新页面
    eventBus.fire(UpdateCollarEvent());
    //判断是否是解绑默认猫项圈
    if (deleteC?.cid == defaultCollarInfo.cid) {
      defaultCollarInfo = null!;
    }
  }

  //获取我的猫列表
  updatePetInfoList() async {
    petInfoList = await FComposer.compose<List<PetInfo>>(FService.pets(),
            FRequestCallback(parse: (data) {
          return PetInfo.listFromJson(data['list']);
        })) ??
        [];
    defaultPetInfo = petInfoList.firstWhere(
        (element) => element.petId == defaultPetInfo.petId,
        orElse: () => defaultPetInfo);
    // AppLog.d('petInfoList = ${petInfoList.length}');
  }

  getToken() async {
    String tokenString =
        StorageManager.sharedPreferences.getString(FStorageKey.accessToken) ??
            '';
    isLogin =
        StorageManager.sharedPreferences.getBool(FStorageKey.hasLogin) ?? false;

    if (isLogin) {
      userToken = UserToken.fromJson(json.decode(tokenString));

      /// 获取手机的UUID
      String uuid = await DeviceId.platformUid;
      String version = await DeviceId.platformVersionCode;
      try {
        await FComposer.compose(
            FService.refresh({
              'client_ver': version,
              'pid': uuid,
              'userid': userToken.userid,
              'refresh_token': userToken.refreshToken
            }),
            FRequestCallback(onSuccess: (data) async {
              userToken.refreshToken = data['refreshToken'];
              userToken.accessToken = data['accessToken'];
              await loginAfter(userToken);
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

  final GeolocatorPlatform _geolocatorPlatform = GeolocatorPlatform.instance;

  Future<void> getCurrentPosition() async {
    final androidSettings = AndroidSettings(
      accuracy: LocationAccuracy.low,
      distanceFilter: 100,
      forceLocationManager: true,
      timeLimit: const Duration(seconds: 4),
    );
    currentPosition = (await _geolocatorPlatform.getLastKnownPosition())!;
    AppLog.d(
        'currentPosition = ${currentPosition.latitude} ${currentPosition.longitude}');
    try {
      await _geolocatorPlatform
          .getCurrentPosition(locationSettings: androidSettings)
          .then((value) {
        currentPosition = value;
        AppLog.d('currentPosition2 = ${value.latitude} ${value.longitude}');
      });
    } catch (e) {}
  }

  Future<bool> _handlePermission() async {
    if (DemoConfig.enabled) {
      // Demo mode: pretend location is granted so login can proceed.
      serviceEnabled = false;
      return true;
    }
    LocationPermission permission;
    serviceEnabled = await _geolocatorPlatform.isLocationServiceEnabled();
    if (serviceEnabled) {
      AppLog.d('Location services are disabled.');
      return false;
    }
    permission = await _geolocatorPlatform.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _geolocatorPlatform.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  factory UserData() {
    return _instance;
  }

  UserData._() : super();
}
