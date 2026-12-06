import 'dart:async';

import 'package:followcat/core/util/fc_sign.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/util/firebase_util.dart';
import 'package:dio/dio.dart';
import 'package:followcat/core/util/device_id.dart';
import 'package:followcat/compat/getx_shim.dart' as Get;

import 'api_paths.dart';
import 'f_service_client.dart';
import 'package:followcat/data/session_store.dart';

abstract class FService {
  static final Dio _dio = FServiceClient().dio;

  /// FC-Sign header value (HMAC-MD5). The secret is sourced from AppSecrets,
  /// not from source code. Kept for backward compatibility; requests are now
  /// signed automatically by [SignInterceptor].
  static String getSign(Map parameter) => fcSign(parameter);

  static post(url, {data}) => _dio.post(url, data: data);

  static delete(url, {data}) => _dio.delete(url, data: data);

  static get(url, {data}) => _dio.get(url, queryParameters: data);

  static put(url, {data}) => _dio.put(url, data: data);

  //邮箱检查去重
  static Future<Response> checkEmail(email) async {
    String pid = await DeviceId.platformUid;
    return post(ApiPaths.checkEmail, data: {"email": email, 'pid': pid});
  }

  //用户ID检查去重
  static Future<Response> checkUser(user) async {
    String pid = await DeviceId.platformUid;
    return post(ApiPaths.checkUser, data: {"user": user, 'pid': pid});
  }

  //用户手机号检查去重
  static Future<Response> checkUserIphone(phone, zone) async {
    String pid = await DeviceId.platformUid;
    return post(ApiPaths.checkPhone,
        data: {"zone": zone, "phone": phone, 'pid': pid});
  }

  //邮箱注册
  static Future<Response> emailRegister(user, email, code) async {
    String pid = await DeviceId.platformUid;
    return post(ApiPaths.register, data: {
      "email": email,
      "vcode": code,
      'pid': pid,
      'user': user,
    });
  }

  //注册邮箱发送验证码（无需access_token）
  static Future<Response> emailRegisterSendCode(email) async {
    String pid = await DeviceId.platformUid;
    return post(ApiPaths.vcodeRegister, data: {'pid': pid, 'email': email});
  }

  //邮箱登录发送验证码（无需access_token）
  static Future<Response> emailLoginSendCode(email) async {
    String pid = await DeviceId.platformUid;
    return post(ApiPaths.vcodeLogin, data: {'pid': pid, 'email': email});
  }

  static Future<Response> delectUserSendCode() async {
    String pid = await DeviceId.platformUid;
    return post(ApiPaths.vcodeDeleteUser,
        data: {'pid': pid, 'userid': SessionStore().userInfo.userid});
  }

  //用户设置更新ID（无需access_token）
  static Future<Response> updateUserAccountSendCode() async {
    String pid = await DeviceId.platformUid;
    return post(ApiPaths.vcodeUpdateAccount,
        data: {'pid': pid, 'userid': SessionStore().userInfo.userid});
  }

  //用户设置更新邮箱
  static Future<Response> updateUserEmailSendCode(email) async {
    String pid = await DeviceId.platformUid;
    return post(ApiPaths.vcodeUpdateEmail, data: {
      'pid': pid,
      'userid': SessionStore().userInfo.userid,
      "email": email
    });
  }

  //重置密码发送验证码
  static Future<Response> emailResetUserPwdSendCode(email) async {
    String pid = await DeviceId.platformUid;
    return post(ApiPaths.vcodeResetUserPwd, data: {'pid': pid, 'email': email});
  }

  //重置密码发送验证码
  static Future<Response> emailResetUserPwd(email, code, pwd) async {
    return post(ApiPaths.resetUserPwd,
        data: {'vcode': code, 'pwd': pwd, 'email': email});
  }

  static Future<Response> resetUserPwd(oldPwd, newPwd) async {
    return put(ApiPaths.userPassword(SessionStore().userToken.userid),
        data: {'old_pwd': oldPwd, 'new_pwd': newPwd});
  }

  //删除宠物发送验证码
  static Future<Response> deletePetCode(String? petId) async {
    String pid = await DeviceId.platformUid;
    return post(ApiPaths.vcodeDeletePet, data: {'pid': pid, 'pet_id': petId});
  }

  //解绑设备发送验证码
  static Future<Response> detach(cid) async {
    String pid = await DeviceId.platformUid;
    return post(ApiPaths.vcodeDetach, data: {'cid': cid, 'pid': pid});
  }

  //支持地区
  static Future<Response> zones() async {
    return get(ApiPaths.zones);
  }

  /* 邮箱登陆*/
  static Future<Response> emailLogin({String? user, String? code}) async {
    String? uuid = await DeviceId.platformUid;

    return post(ApiPaths.loginVCode,
        data: {'email': user, 'vcode': code, 'pid': uuid});
  }

  /* 登陆*/
  static Future<Response> login({String? user, String? pwd}) async {
    String? uuid = await DeviceId.platformUid;

    return post(ApiPaths.loginPassword,
        data: {'user': user, 'pwd': pwd, 'pid': uuid});
  }

  static Future<Response> otherLogin(data) async {
    return post(ApiPaths.thirdLogin, data: data);
  }

  /* 发送验证码*/
  static Future<Response> smsSend(phone, zone) async {
    String? uuid = await DeviceId.platformUid;
    return post(ApiPaths.smsSend,
        data: {'pid': uuid, 'lang': "EN", 'zone': zone, 'phone': phone});
  }

  /* 验证码登陆*/
  static Future<Response> smsLogin(phone, zone, vcode) async {
    return post(ApiPaths.smsLogin,
        data: {'vcode': vcode, 'zone': zone, 'phone': phone});
  }

  /* 上传丢失宠物头像 */
  static Future<String?> updateLostPet(String path, {String? uuid}) async {
    final name = path.substring(path.lastIndexOf('/') + 1);
    final image = await MultipartFile.fromFile(path, filename: name);
    final id = uuid ?? await DeviceId.platformUid;
    final response = await FServiceClient().dio.post(ApiPaths.uploadLostPet(id),
        data: FormData.fromMap({'file': image}));
    final envelope = response.data;
    if (envelope is Map && envelope['code'] == 0) {
      final payload = envelope['data'];
      if (payload is Map && payload['path'] is String) {
        return payload['path'] as String;
      }
    }
    return null;
  }

  /* 刷新token*/
  static Future<Response> refresh(data) async {
    return post(ApiPaths.refresh, data: data);
  }

  //获取个人信息
  static Future<Response> userInfo() async {
    return get(ApiPaths.user(SessionStore().userToken.userid));
  }

  //更新个人信息
  static Future<Response> updateUser(data) async {
    return put(ApiPaths.user(SessionStore().userToken.userid), data: data);
  }

  //新增宠物
  static Future<Response> addPets(data) async {
    return post(ApiPaths.petCreate, data: data);
  }

  //移除
  static Future<Response> removePet(data, String? code) async {
    return delete(ApiPaths.petDelete(data, code));
  }

  //获取用户名下宠物
  static Future<Response> pets({userId}) async {
    return get(ApiPaths.pets(userId ?? SessionStore().userToken.userid));
  }

  //获取宠物信息
  static Future<Response> petInfo(petId) async {
    return get(ApiPaths.pet(petId));
  }

  //更新宠物信息
  static Future<Response> updatePetInfo(petId, data) async {
    return put(ApiPaths.pet(petId), data: data);
  }

  //更新宠物动态
  static Future<Response> updatePetStatus(petId, status) async {
    return put(ApiPaths.petStatus(petId), data: {'status': status});
  }

  //获取宠物头像列表
  static Future<Response> getPetAvatars(family, shape) async {
    return get(ApiPaths.avatars(family, shape));
  }

  //查询品种
  static Future<Response> breeds() async {
    return get(ApiPaths.breeds);
  }

  //更新用户配置
  static Future<Response> updateConf(data) async {
    return put(ApiPaths.conf(SessionStore().userToken.userid), data: data);
  }

  //更新没有项圈宠物的位置
  static Future<Response> uploadPetNoCollarLocation(pet, lo, la) async {
    return put(ApiPaths.petGpsUpload(pet), data: {'lo': lo, 'la': la});
  }

  static Future<Response> getConf() async {
    return get(ApiPaths.conf(SessionStore().userToken.userid));
  }

  static Future<Response> fcmToken() async {
    String pid = await DeviceId.platformUid;
    FirebaseUtil firebaseUtil = Get.put(FirebaseUtil());
    String fcmToken = await firebaseUtil.getFCMToken();
    return put(ApiPaths.fcmToken, data: {'pid': pid, 'fcm_token': fcmToken});
  }

  //设备管理
  //绑定设备
  static Future<Response> collar(data) async {
    return post(ApiPaths.collarBind, data: data);
  }

  //设置项圈工作模式 0：普通模式；1：省电模式；2：高频模式
  static Future<Response> collarMode(cid, mode) async {
    return put(ApiPaths.collarMode(cid), data: {'mode': mode});
  }

  //设置项圈是否可见 0：不可见；1：可见；
  static Future<Response> collarVisible(cid, visible) async {
    return put(ApiPaths.collarVisible(cid), data: {'visible': visible});
  }

  //控制项圈拍照
  static Future<Response> snapshot(cid, {flash = 2}) async {
    return put(ApiPaths.collarSnapshot(cid), data: {'type': 0, 'flash': flash});
  }

  //控制项圈报警
  static Future<Response> buzz(cid, open) async {
    return put(ApiPaths.collarBuzz(cid), data: {'open': open});
  }

  //控制项圈连接wifi/热点  1: 设置wifi；2: 设置热点，3修改wifi
  static Future<Response> setCollarHotspot(hotspots, type, cid) async {
    return put(ApiPaths.collarHotspot(cid),
        data: {'hotspots': hotspots, 'type': type});
  }

  //更新项圈当前电量
  static Future<Response> battery(cid) async {
    return put(ApiPaths.collarBattery(cid),
        data: {'ts': DateTime.now().millisecondsSinceEpoch});
  }

  //项圈复位
  static Future<Response> reset(cid) async {
    return put(ApiPaths.collarReset(cid),
        data: {'ts': DateTime.now().millisecondsSinceEpoch});
  }

  //解绑设备
  static Future<Response> deleteCollar(cid, code) async {
    return delete(ApiPaths.collar(cid, vcode: code));
  }

  //三. 项圈GPS数据和图片展示

  //获取用户管理的项圈
  static Future<Response> userCollars() async {
    return get(ApiPaths.collars(SessionStore().userToken.userid));
  }

  // 获取指定项圈
  static Future<Response> particularCollar(cid) async {
    return get(ApiPaths.collar(cid));
  }

  //获取我的猫的定位信息
  static Future<Response> myCatGps(pid) async {
    return get(ApiPaths.gps(pid));
  }

  //获取周边猫的位置(按条件筛选)
  static Future<Response> neighbours(data) async {
    return get(ApiPaths.neighbours, data: data);
  }

  //4获取设备最近时间的轨迹
  static Future<Response> track(pid, duration) async {
    return get(ApiPaths.track(pid), data: {'duration': duration});
  }

  //5获取指定抓拍图片
  static Future<Response> getPic(picId) async {
    return get(ApiPaths.pic(picId));
  }

  //6获取用户图库
  static Future<Response> getPics() async {
    // The backend expects the owner's user id and enforces requester == path id.
    return get(ApiPaths.pics(SessionStore().userToken.userid));
  }

  // 删除图片
  static Future<Response> deletePic(pic_id) async {
    return delete(ApiPaths.picDelete(pic_id));
  }

  //社交
  //1关注 petId自己猫，friendPetId 即将关注取关的方猫
  static Future<Response> follow(friendPetId) async {
    return post(ApiPaths.following, data: {
      'pet_id': UserData().defaultPetInfo.petId,
      'friend_pet_id': friendPetId
    });
  }

  //2、取关
  static Future<Response> deleteFollow(friendPetId) async {
    return delete(
        ApiPaths.unfollow(UserData().defaultPetInfo.petId, friendPetId));
  }

  //3、关注列表
  static Future<Response> followList({String? petId}) async {
    if ((petId ?? "").isEmpty) {
      petId = UserData().defaultPetInfo.petId!;
    }
    return get(ApiPaths.followingList(petId));
  }

  //4、注销账号
  static Future<Response> accountCancellation(String? code) async {
    return delete(ApiPaths.userDelete(SessionStore().userInfo.userid, code));
  }

  //4、粉丝列表
  static Future<Response> followerList({String? petId}) async {
    if ((petId ?? "").isEmpty) {
      petId = UserData().defaultPetInfo.petId!;
    }
    return get(ApiPaths.followers(petId));
  }

  //B). 聊天（使用websocket实现）
  static Future<Response> officalList() async {
    String pid = await DeviceId.platformUid;
    return get(ApiPaths.pushMessages(pid), data: {'page': 1, "size": 10});
  }

  // 发布丢失信息
  static Future<Response> postLost(data) async {
    return post(ApiPaths.lostPublish, data: data);
  }

  // 获取丢失信息
  static Future<Response> getLost(data) async {
    return get(ApiPaths.lost(data));
  }

  // 获取用户丢失宠物列表
  static Future<Response> getMineLostPet() async {
    return get(ApiPaths.lostPets);
  }

  // 获取附近丢失列表
  static Future<Response> getNeighborLost(String lo, String la) async {
    return get(ApiPaths.nearbyLostPetsAt(lo, la));
  }

  // 收藏丢失信息
  static Future<Response> collectLost(String id) async {
    return post(ApiPaths.lostCollection,
        data: {"userid": SessionStore().userInfo.userid, "pet_id": id});
  }

  // 取消收藏丢失信息
  static Future<Response> cancelCollection(String id) async {
    return delete(
        ApiPaths.lostCollectionItem(SessionStore().userInfo.userid, id));
  }

  // 获取用户收藏的丢失信息
  static Future<Response> getLostCollection() async {
    return get(ApiPaths.lostCollections(SessionStore().userInfo.userid));
  }

  // 打开/关闭丢失开关
  static Future<Response> changeLostPetStatus(String? petId, int off) async {
    return put(ApiPaths.lostIsLost(petId), data: {'is_lost': off});
  }

  // 删除丢猫信息
  static Future<Response> delectedLostPet(
    String? petId,
  ) async {
    return delete(ApiPaths.lost(petId));
  }
}
