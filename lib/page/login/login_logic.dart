import 'dart:async';

import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/user_token.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../base_widget/popup_window.dart';
import '../../common/f_color.dart';
import '../../model/zone_info.dart';

class LoginLogic extends GetxController {
  // var account = 'nml@followcat.us'.obs;
  // var password = '123456789'.obs;
  var account = ''.obs;
  var password = ''.obs;
  var agree = false.obs;
  var eye = true.obs;
  var lang = ''.obs;
  var isPwdLogin = false.obs;
  var sendText = '${'Send'.tr}'.obs;
  bool canSendCode = true;
  int codeLength = 60;
  var code = ''.obs;
  bool loginStatusTip = false;
  Timer timer;
  TextEditingController codePwdController = TextEditingController();
  var selectZone = ZoneInfo().obs;
  var zoneList = <ZoneInfo>[].obs;

  @override
  void onInit() async {
    lang.value =
        StorageManager.sharedPreferences.getString(FStorageKey.language) ==
                'zh_CN'
            ? '简体中文'
            : 'English';
    zoneList.value = await FComposer.compose<List<ZoneInfo>>(FService.zones(),
        FRequestCallback(parse: (data) {
      return ZoneInfo.listFromJson(data['list']);
    }));
    if (FUtil.isNotEmptyList(zoneList)) selectZone.value = zoneList[0];
    super.onInit();
  }

  //输入框
  inputAccount(v) {
    account.value = v;
  }

  loginType() {
    isPwdLogin.value = !isPwdLogin.value;
    codePwdController.text = "";
  }

  // inputPassword(v) {
  //   password.value = v;
  // }
  //
  // inputCode(v) {
  //   code.value = v;
  // }

  //协议勾选
  clickAgree() {
    agree.value = !(agree.value);
  }

  clickEye() {
    eye.value = !eye.value;
  }

  sendCode() async {
    if (FUtil.isEmptyString(account.value)) {
      FTips.toast('login_tip2'.tr);
      return;
    }
    if (canSendCode) {
      try {
        canSendCode = false;
        await FComposer.compose(
            FService.emailLoginSendCode(account.value),
            FRequestCallback(onSuccess: (data) {
              sendText.value = '$codeLength ${'Second'.tr}';
              print('sendText = ${sendText.value}');
              timer?.cancel();
              timer = Timer.periodic(Duration(seconds: 1), (timer) {
                if (codeLength == 0) {
                  sendText.value = 'Send'.tr;
                  timer?.cancel();
                  codeLength = 60;
                  canSendCode = true;
                  timer = null;
                } else {
                  codeLength = codeLength - 1;
                  sendText.value = '$codeLength ${'Second'.tr}';
                }
                print('sendText = ${sendText.value}');
              });
            }, parse: (data) {
              return data;
            }, onComplete: (d) {
              if (!d) {
                canSendCode = true;
              }
            }));
      } catch (e) {
        canSendCode = true;
        sendText.value = 'Send'.tr;
      }
    }
  }

  login(BuildContext context) async {
    if (FUtil.isEmptyString(account.value)) {
      FTips.toast('login_tip2'.tr);
      return;
    }

    if (FUtil.isEmptyString(codePwdController.text)) {
      FTips.toast(isPwdLogin.value ? 'login_tip3'.tr : 'login_tip4'.tr);
      return;
    }

    if (agree.value == false) {
      FTips.toast('login_tip1'.tr);
      return;
    }
    showLogin(context);
    try {
      if (isPwdLogin.value) {
        // account.value = '3598267954@qq.com';
        // password.value = 'epilogue616';
        // account.value = '615294397@qq.com';
        // password.value = '123456';
        await FComposer.compose<UserToken>(
            FService.login(user: account.value, pwd: codePwdController.text),
            FRequestCallback(onSuccess: (data) async {
              await UserData().loginAfter(data);
              codePwdController.text = '';
              hideLogin(context);
            }, parse: (data) {
              return UserToken.fromJson(data);
            }));
      } else {
        // account.value = '615294397@qq.com';
        // code.value = '123456';
        await FComposer.compose<UserToken>(
            FService.emailLogin(
                user: account.value, code: codePwdController.text),
            FRequestCallback(onSuccess: (data) async {
              await UserData().loginAfter(data);
              codePwdController.text = '';
              hideLogin(context);
            }, parse: (data) {
              return UserToken.fromJson(data);
            }));
      }
    } catch (e) {
      hideLogin(context);
      FTips.toast('Service exception'.tr);
    }
  }

  otherLogin(data) async {
    await FComposer.compose<UserToken>(
        FService.otherLogin(data),
        FRequestCallback(onSuccess: (data) async {
          await UserData().loginAfter(data);
        }, parse: (data) {
          return UserToken.fromJson(data);
        }));
  }

  showLogin(BuildContext context) {
    // loginStatusTip = true;
    // PopupWindow.show(context, LoadingFrameItem(), clickBackDismiss: false);
  }

  hideLogin(BuildContext context) {
    // if (loginStatusTip) {
    //   loginStatusTip = false;
    //   Navigator.of(context).pop();
    // }
  }

  Widget LoadingFrameItem() {
    return Container(
        margin: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text("Login...", style: FStyle.getBTS(18)),
            SizedBox(
              height: 10,
            ),
            SizedBox(
              height: 50,
              width: 50,
              child: CircularProgressIndicator(
                  // value:0.5,
                  strokeWidth: 12,
                  backgroundColor: Color(0xff9AA6D1),
                  valueColor:
                      AlwaysStoppedAnimation<Color>(FColor.colorBlue6C8AF4)),
            ),
          ],
        ));
  }

  @override
  void dispose() {
    timer?.cancel();
    timer = null;
    codePwdController = null;
    super.dispose();
  }
}
