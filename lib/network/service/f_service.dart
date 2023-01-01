import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fluttertoast/fluttertoast.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/util/f_util.dart';
import 'package:followcat/util/firebase_util.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_getuuid/flutter_getuuid.dart';
import 'package:get/get.dart' as Get;
import 'package:image_gallery_saver/image_gallery_saver.dart';

import '../../util/f_util.dart';
import 'f_service_client.dart';
import 'f_service_config.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

abstract class FService {
  static const String wechatAppId = 'wx72d46218bb2d9f17';
  static const String wechatSecretId = 'b9d3697ee0ad298bb429da53ffbe8002';
  static const String qqAppId = '1111486132';
  static const String wbAppId = '3634159649';
  static const String tempType = 'wap';
  static Dio _dio = FServiceClient().dio;

  static addHeader(token) {
    removeHeader();
    _dio.options.headers.addAll({
      "Authorization": 'Bearer $token',
    });
  }

  static removeHeader() {
    _dio.options.headers = {};
  }

  static String getSign(Map parameter) {
    var _textToEncrypt = utf8.encode(json.encode(parameter));
    var key = utf8.encode('6haggb2ys1o216q7nojsptkzn1sasjtu');
    var hmacMd5 = new Hmac(md5, key);
    var encryptResult = hmacMd5.convert(_textToEncrypt);
    return encryptResult.toString();
  }

  static addSign(Map data) {
    _dio.options.headers.addAll({
      "FC-Sign": getSign(data),
    });
  }

  static post(url, {data}) {
    addSign(data);
    return _dio.post(url, data: data);
  }

  static delete(url, {data}) {
    addSign(data);
    return _dio.delete(url, data: data);
  }

  static get(url, {data}) {
    addSign(data);
    return _dio.get(url, queryParameters: data);
  }

  static put(url, {data}) {
    addSign(data);
    return _dio.put(url, data: data);
  }

  //保存图片到本地相册
  static savePic(String url) async {
    if (FUtil.isEmptyString(url)) {
      return;
    }
    url = FUtil.getUrl(url);
    String name = url.substring(url.lastIndexOf("/") + 1, url.length);
    FLoading.show();
    try {
      var response = await Dio()
          .get(url, options: Options(responseType: ResponseType.bytes));
      final result = await ImageGallerySaver.saveImage(
          Uint8List.fromList(response.data),
          quality: 60,
          name: name);
      if (Platform.isIOS) {
        if (result) {
          FTips.toast('Save Success'.tr);
        } else {
          FTips.toast('Save Error'.tr);
        }
      } else {
        if (result != null) {
          FTips.toast('Save Success'.tr);
        } else {
          FTips.toast('Save Error'.tr);
        }
      }
      FLoading.dismiss();
    } catch (e) {
      FLoading.dismiss();
    }
  }

  static getSavePicPath(String url) async {
    if (FUtil.isEmptyString(url)) {
      return;
    }
    FLoading.show();
    url = FUtil.getUrl(url);
    String name = url.substring(url.lastIndexOf("/") + 1, url.length);
    try {
      var response = await Dio()
          .get(url, options: Options(responseType: ResponseType.bytes));
      Directory documentDirectory = await getApplicationDocumentsDirectory();
      File file = new File(join(documentDirectory.path, name));
      if (!file.existsSync()) {
        file.writeAsBytesSync(Uint8List.fromList(response.data));
      }
      FLoading.dismiss();
      return file.path;
    } catch (e) {
      FLoading.dismiss();
      print(e);
    }
  }

  //邮箱检查去重
  static Future<Response> checkEmail(email) async {
    if(!FUtil.isValidEmail(email)){
      FTips.toast('EMail error');
      return null;
    }
    String pid = await FlutterGetuuid.platformUid;
    return post('/v1/check_email', data: {"email": email, 'pid': pid});
  }

  //用户ID检查去重
  static Future<Response> checkUser(user) async {
    String pid = await FlutterGetuuid.platformUid;
    return post('/v1/check_user', data: {"user": user, 'pid': pid});
  }

  //用户手机号检查去重
  static Future<Response> checkUserIphone(phone,zone) async {
    String pid = await FlutterGetuuid.platformUid;
    return post('/v1/check_phone', data: {"zone":zone,"phone": phone, 'pid': pid});
  }

  //邮箱注册
  static Future<Response> emailRegister(user, email, code) async {
    if(!FUtil.isValidEmail(email)){
      FTips.toast('EMail error');
      return null;
    }
    String pid = await FlutterGetuuid.platformUid;
    return post('/v1/register', data: {
      "email": email,
      "vcode": code,
      'pid': pid,
      'user': user,
    });
  }

  //注册邮箱发送验证码（无需access_token）
  static Future<Response> emailRegisterSendCode(email) async {
    if(!FUtil.isValidEmail(email)){
      FTips.toast('EMail error');
      return null;
    }
    String pid = await FlutterGetuuid.platformUid;
    return post('/v1/vcode/register', data: {'pid': pid, 'email': email});
  }

  //邮箱登录发送验证码（无需access_token）
  static Future<Response> emailLoginSendCode(email) async {
    if(!FUtil.isValidEmail(email)){
      FTips.toast('EMail error');
      return null;
    }
    String pid = await FlutterGetuuid.platformUid;
    return post('/v1/vcode/login', data: {'pid': pid,'email': email });
  }

  static Future<Response> delectUserSendCode() async {
    String pid = await FlutterGetuuid.platformUid;
    return post('/v1/vcode/delete_user', data: {'pid': pid,'userid': UserData().userInfo.userid });
  }

  //邮箱登录发送验证码（无需access_token）
  static Future<Response> email(email) async {
    if(!FUtil.isValidEmail(email)){
      FTips.toast('EMail error');
      return null;
    }
    String pid = await FlutterGetuuid.platformUid;
    return post('/v1/vcode/login', data: {'pid': pid,'email': email });
  }

  //用户设置更新ID（无需access_token）
  static Future<Response> updateUserAccountSendCode() async {
    String pid = await FlutterGetuuid.platformUid;
    return post('/v1/vcode/update_user_account', data: {'pid': pid, 'userid': UserData().userInfo.userid});
  }

  //用户设置更新邮箱
  static Future<Response> updateUserEmailSendCode(email) async {
    if(!FUtil.isValidEmail(email)){
      FTips.toast('EMail error');
      return null;
    }
    String pid = await FlutterGetuuid.platformUid;
    return post('/v1/vcode/update_email', data: {'pid': pid, 'userid': UserData().userInfo.userid,"email": email});
  }

  //重置密码发送验证码
  static Future<Response> emailResetUserPwdSendCode(email) async {
    if(!FUtil.isValidEmail(email)){
      FTips.toast('EMail error');
      return null;
    }
    String pid = await FlutterGetuuid.platformUid;
    return post('/v1/vcode/reset_user_pwd', data: {'pid': pid, 'email': email});
  }

  //重置密码发送验证码
  static Future<Response> emailResetUserPwd(email, code, pwd) async {
    if(!FUtil.isValidEmail(email)){
      FTips.toast('EMail error');
      return null;
    }
    return post('/v1/reset_user_pwd',
        data: {'vcode': code, 'pwd': pwd, 'email': email});
  }

  static Future<Response> resetUserPwd(oldPwd, newPwd) async {
    return put('/v1/user/${UserData().userToken.userid}/pwd',
        data: {'old_pwd': oldPwd, 'new_pwd': newPwd});
  }

  //删除宠物发送验证码
  static Future<Response> deletePetCode(String petId) async {
    String pid = await FlutterGetuuid.platformUid;
    return post('/v1/vcode/delete_pet', data: {'pid': pid, 'pet_id': petId});
  }
  //解绑设备发送验证码
  static Future<Response> detach(cid) async {
    String pid = await FlutterGetuuid.platformUid;
    return post('/v1/vcode/detach', data: {'cid': cid, 'pid': pid});
  }

  //支持地区
  static Future<Response> zones() async {
    return get('/v1/zones');
  }

  /* 邮箱登陆*/
  static Future<Response> emailLogin({String user, String code}) async {
    String uuid = await FlutterGetuuid.platformUid;

    return post('/v1/login/vcode',
        data: {'email': user, 'vcode': code, 'pid': uuid});
  }

  /* 登陆*/
  static Future<Response> login({String user, String pwd}) async {
    String uuid = await FlutterGetuuid.platformUid;

    return post('/v1/login', data: {'user': user, 'pwd': pwd, 'pid': uuid});
  }

  static Future<Response> otherLogin(data) async {
    return post('/v1/third_login', data: data);
  }

  /* 发送验证码*/
  static Future<Response> smsSend(phone, zone) async {
    String uuid = await FlutterGetuuid.platformUid;
    return post('/v1/sms/send',
        data: {'pid': uuid, 'lang': "EN", 'zone': zone, 'phone': phone});
  }

  /* 验证码登陆*/
  static Future<Response> smsLogin(phone, zone, vcode) async {
    return post('/v1/sms/login',
        data: {'vcode': vcode, 'zone': zone, 'phone': phone});
  }

  /* 上传头像*/
  static Future<String> updateAvt(String path, {String uuid}) async {
    var name = path.substring(path.lastIndexOf("/") + 1, path.length);
    var image = await MultipartFile.fromFile(
      path,
      filename: name,
    );
    print('name := $name');
    FormData formData = FormData.fromMap({
      "file": image,
    });
    BaseOptions options =
        BaseOptions(baseUrl: FServiceConfig().baseUrl, headers: {
      "Authorization": 'Bearer ${UserData().userToken.accessToken}',
    });
    options.contentType = "multipart/form-data";
    print('updateAvt = ${options.headers}');

    Response response =
        await Dio(options).post('/v1/upload/avt', data: formData);
    print(
        'response statusCode = ${response.statusCode} data = ${response.data} extra = ${response.extra}');
    if (response.data != null) {
      Map data = json.decode(response.data);
      return data['path'];
    }
    return null;
  }

  /* 上传丢失宠物头像*/
  static Future<String> updateLostPet(String path) async {
    var name = path.substring(path.lastIndexOf("/") + 1, path.length);
    var image = await MultipartFile.fromFile(
      path,
      filename: name,
    );
    print('name := $name');
    FormData formData = FormData.fromMap({"file": image});
    BaseOptions options =
        BaseOptions(baseUrl: FServiceConfig().baseUrl, headers: {
      "Authorization": 'Bearer ${UserData().userToken.accessToken}',
    });
    options.contentType = "multipart/form-data";
    print('updateAvt = ${options.headers}');

    Response response =
        await Dio(options).post('/v1/upload/lostpet', data: formData);
    print(
        'response statusCode = ${response.statusCode} data = ${response.data} extra = ${response.extra}');
    if (response.data != null) {
      Map data = json.decode(response.data);
      return data['path'];
    }
    return null;
  }

  /* 刷新token*/
  static Future<Response> refresh(data) async {
    return post('/v1/refresh', data: data);
  }

  //获取个人信息
  static Future<Response> userInfo() async {
    return get('/v1/user/${UserData().userToken.userid}');
  }

  //更新个人信息
  static Future<Response> updateUser(data) async {
    return put('/v1/user/${UserData().userToken.userid}', data: data);
  }

  //新增宠物
  static Future<Response> addPets(data) async {
    return post('/v1/pet', data: data);
  }

  //移除
  static Future<Response> removePet(data, String code) async {
    return delete('/v1/pet/$data?vcode=$code');
  }

  //获取用户名下宠物
  static Future<Response> pets({userId}) async {
    return get('/v1/pets/${userId ?? UserData().userToken.userid}');
  }

  //获取宠物信息
  static Future<Response> petInfo(petId) async {
    return get('/v1/pet/$petId');
  }

  //更新宠物信息
  static Future<Response> updatePetInfo(petId, data) async {
    return put('/v1/pet/$petId', data: data);
  }

  //更新宠物动态
  static Future<Response> updatePetStatus(petId, status) async {
    return put('/v1/pets/$petId/status', data: {'status': status});
  }

  //获取宠物头像列表
  static Future<Response> getPetAvatars(family, shape) async {
    return get('/v1/avatars?family=$family&shape=$shape');
  }

  //查询品种
  static Future<Response> breeds() async {
    return get('/v1/breeds');
  }

  //更新用户配置
  static Future<Response> updateConf(data) async {
    return put('/v1/conf/${UserData().userToken.userid}', data: data);
  }

  //更新没有项圈宠物的位置
  static Future<Response> uploadPetNoCollarLocation(pet,lo,la) async {
    return put('/v1/pet/$pet/gps', data: {'lo': lo,'la': la});
  }

  static Future<Response> getConf() async {
    return get('/v1/conf/${UserData().userToken.userid}');
  }

  static Future<Response> fcmToken() async {
    String pid = await FlutterGetuuid.platformUid;
    FirebaseUtil firebaseUtil = Get.Get.put(FirebaseUtil());
    String fcmToken = await firebaseUtil.getFCMToken();
    return put('/v1/fcm_token', data: {'pid': pid, 'fcm_token': fcmToken});
  }

  //设置wifi
  static Future<Response> setWifi(name, pwd, {cid}) async {
    Map<String, dynamic> param = {
      'wifi': {'ssid': name, 'pwd': pwd}
    };
    if (cid != null) {
      param['cid'] = cid;
    }
    return put('/v1/user/${UserData().userToken.userid}/wifi', data: param);
  }

  //设置热点
  static Future<Response> setHotspot(hotspots) async {
    return put('/v1/user/${UserData().userToken.userid}/hotspot',
        data: {'hotspots': hotspots});
  }

  //设备管理
  //绑定设备
  static Future<Response> collar(data) async {
    return post('/v1/collar', data: data);
  }

  //设置项圈工作模式 0：普通模式；1：省电模式；2：高频模式
  static Future<Response> collarMode(cid, mode) async {
    return put('/v1/collar/$cid/mode', data: {'mode': mode});
  }

  //设置项圈是否可见 0：不可见；1：可见；
  static Future<Response> collarVisible(cid, visible) async {
    return put('/v1/collar/$cid/visible', data: {'visible': visible});
  }


  //控制项圈拍照
  static Future<Response> snapshot(cid, {flash = 2}) async {
    return put('/v1/collar/$cid/snapshot', data: {'type': 0, 'flash': flash});
  }

  //控制项圈报警
  static Future<Response> buzz(cid, open) async {
    return put('/v1/collar/$cid/buzz', data: {'open': open});
  }

  //控制项圈连接wifi/热点  1: 设置wifi；2: 设置热点，3修改wifi
  static Future<Response> setCollarHotspot(hotspots, type, cid) async {
    return put('/v1/collar/$cid/hotspot',
        data: {'hotspots': hotspots, 'type': type});
  }

  //控制项圈连接热点
  static Future<Response> hotspot(cid) async {
    return put('/v1/collar/$cid/hotspot');
  }

  //更新项圈当前电量
  static Future<Response> battery(cid) async {
    return put('/v1/collar/$cid/battery',
        data: {'ts': DateTime.now().millisecondsSinceEpoch});
  }

  //项圈复位
  static Future<Response> reset(cid) async {
    return put('/v1/collar/$cid/reset', data: {'ts':DateTime.now().millisecondsSinceEpoch});
  }

  //解绑设备
  static Future<Response> deleteCollar(cid, code) async {
    return delete('/v1/collar/$cid?vcode=$code');
  }

  //三. 项圈GPS数据和图片展示

  //获取用户管理的项圈
  static Future<Response> userCollars() async {
    return get('/v1/collars/${UserData().userToken.userid}');
  }

  // 获取指定项圈
  static Future<Response> particularCollar(cid) async {
    return get('/v1/collar/$cid');
  }

  //获取我的猫的定位信息
  static Future<Response> myCatGps(pid) async {
    return get('/v1/gps/$pid');
  }

  //获取周边猫的位置(按条件筛选)
  static Future<Response> neighbours(data) async {
    return get('/v1/neighbours', data: data);
  }

  //4获取设备最近时间的轨迹
  static Future<Response> track(pid, duration) async {
    return get('/v1/track/$pid', data: {'duration': duration});
  }

  //5获取指定抓拍图片
  static Future<Response> getPic(picId) async {
    return get('/v1/pic/$picId');
  }

  //6获取用户图库
  static Future<Response> getPics() async {
    return get('/v1/pics/${UserData().defaultPetInfo.petId}');
    // return get('/v1/pics/${UserData().userInfo.userid}');
  }
  //7获取用户猫图库
  static Future<Response> getCatPics() async {
    return get('/v1/pics/${UserData().defaultPetInfo.petId}');
  }
  //8获取用户设备步数
  static Future<Response> getSteps() async {}

  // 删除图片
  static Future<Response> deletePic(pic_id) async {
    return delete("/v1/pic/$pic_id");
  }

  //社交
  //1关注 petId自己猫，friendPetId 即将关注取关的方猫
  static Future<Response> follow(friendPetId) async {
    return post('/v1/following', data: {
      'pet_id': UserData().defaultPetInfo.petId,
      'friend_pet_id': friendPetId
    });
  }

  //2、取关
  static Future<Response> deleteFollow(friendPetId) async {
    return delete(
        '/v1/following/${UserData().defaultPetInfo.petId}/$friendPetId');
  }

  //3、关注列表
  static Future<Response> followList({String petId}) async {
    if ((petId ?? "").isEmpty) { petId = UserData().defaultPetInfo.petId; }
    return get('/v1/following/$petId');
  }

  //3、关注列表
  static Future<Response> followListCount(String petId) async { return get('/v1/following/$petId'); }

  //4、注销账号
  static Future<Response> accountCancellation(String code) async {
    return delete('/v1/user/${UserData().userInfo.userid}?vcode=$code');
  }

  //4、粉丝列表
  static Future<Response> followerListCount(String petId) async {
    return get('/v1/follower/$petId');
  }

  //4、粉丝列表
  static Future<Response> followerList({String petId}) async {
    if ((petId ?? "").isEmpty) {
      petId = UserData().defaultPetInfo.petId;
    }
    return get('/v1/follower/$petId');
  }

  //5、拉黑
  static Future<Response> blocked(friendPetId) async {
    return put('/v1/pet/blocked', data: {
      'pet_id': UserData().defaultPetInfo.petId,
      'friend_pet_id': friendPetId
    });
  }

  //6、拉黑列表
  static Future<Response> blockedList() async {
    return get('/v1/blocked/${UserData().defaultPetInfo.petId}');
  }

  //B). 聊天（使用websocket实现）
  static Future<Response> officalList() async {
    String pid = await FlutterGetuuid.platformUid;
    return get('/v1/push_msg/$pid', data: {'page': 1, "size": 10});
  }

  // 发布丢失信息
  static Future<Response> postLost(data) async {
    return post('/v1/lost', data: data);
  }

  // 获取丢失信息
  static Future<Response> getLost(data) async {
    return get('/v1/lost/$data');
  }

  // 删除丢失信息
  static Future<Response> deleteLost() async {
    return delete('/v1/lost/${UserData().defaultPetInfo.petId}');
  }

  // 获取用户丢失宠物列表
  static Future<Response> getMineLostPet() async {
    return get('/v1/lost_pets');
  }

  // 获取附近丢失列表
  static Future<Response> getNeighborLost(String lo, String la) async {
    return get('/v1/neighbours/lost_pets?lo=$lo&la=$la');
  }

  // 收藏丢失信息
  static Future<Response> collectLost(String id) async {
    return post('/v1/lost_collection',
        data: {"userid": UserData().userInfo.userid, "pet_id": id});
  }

  // 取消收藏丢失信息
  static Future<Response> cancelCollection(String id) async {
    return delete('/v1/lost_collection/${UserData().userInfo.userid}/$id');
  }

  // 获取用户收藏的丢失信息
  static Future<Response> getLostCollection() async {
    return get(
        '/v1/lost_collection/${UserData().userInfo.userid}');
  }

  // 打开/关闭丢失开关
  static Future<Response> changeLostPetStatus(String petId, int off) async {
    return put('/v1/lost/$petId/is_lost', data: {'is_lost': off});
  }
  // 删除丢猫信息
  static Future<Response> delectedLostPet(String petId, ) async {
    return delete('/v1/lost/$petId');
  }

}
