import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/data/auth_controller.dart';
import 'package:followcat/model/user_token.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_util.dart';
import 'package:flutter/material.dart';
import 'package:followcat/common/language.dart';
import 'package:followcat/data/app_controller.dart';

import '../../common/f_color.dart';
import '../../model/zone_info.dart';
import 'package:followcat/util/countdown.dart';

class LoginLogic extends AppController {
  // var account = 'nml@followcat.us'.obs;
  // var password = '123456789'.obs;
  final ValueNotifier<String> account = ValueNotifier<String>('');
  final ValueNotifier<String> password = ValueNotifier<String>('');
  final ValueNotifier<bool> agree = ValueNotifier<bool>(false);
  final ValueNotifier<bool> eye = ValueNotifier<bool>(true);
  final ValueNotifier<String> lang = ValueNotifier<String>('');
  final ValueNotifier<bool> isPwdLogin = ValueNotifier<bool>(false);
  final ValueNotifier<String> sendText = ValueNotifier<String>('Send'.tr);
  bool canSendCode = true;
  final ValueNotifier<String> code = ValueNotifier<String>('');
  bool loginStatusTip = false;
  TextEditingController codePwdController = TextEditingController();
  final ValueNotifier<ZoneInfo> selectZone =
      ValueNotifier<ZoneInfo>(ZoneInfo());
  final ValueNotifier<List<ZoneInfo>> zoneList =
      ValueNotifier<List<ZoneInfo>>(<ZoneInfo>[]);

  late final Countdown _countdown = Countdown(
    seconds: 60,
    onTick: (remaining) => sendText.value = '$remaining ${'Second'.tr}',
    onFinished: () {
      sendText.value = 'Send'.tr;
      canSendCode = true;
    },
  );

  @override
  void onInit() async {
    lang.value =
        StorageManager.sharedPreferences.getString(FStorageKey.language) ==
                'zh_CN'
            ? 'Simplified Chinese'.tr
            : 'English';
    zoneList.value = await FComposer.compose<List<ZoneInfo>>(FService.zones(),
            FRequestCallback(parse: (data) {
          return ZoneInfo.listFromJson(data['list']);
        })) ??
        <ZoneInfo>[];
    if (FUtil.isNotEmptyList(zoneList.value)) {
      selectZone.value = zoneList.value[0];
    }
    super.onInit();
  }

  // input field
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

  // agreement checkbox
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
              _countdown.start();
            }, parse: (data) {
              return data;
            }, onComplete: (d) {
              if (d) {
                canSendCode = true;
              }
            }));
      } catch (e) {
        canSendCode = true;
        sendText.value = 'Send'.tr;
      }
    }
  }

  login() async {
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
    try {
      if (isPwdLogin.value) {
        // account.value = '3598267954@qq.com';
        // password.value = 'epilogue616';
        // account.value = '615294397@qq.com';
        // password.value = '123456';
        await FComposer.compose<UserToken>(
            FService.login(user: account.value, pwd: codePwdController.text),
            FRequestCallback(onSuccess: (data) async {
              await AuthController().loginAfter(data);
              codePwdController.text = '';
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
              await AuthController().loginAfter(data);
              codePwdController.text = '';
            }, parse: (data) {
              return UserToken.fromJson(data);
            }));
      }
    } catch (e) {
      FTips.toast('Service exception'.tr);
    }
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

  Widget loadingFrameItem() {
    return Container(
        margin: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text("Login...", style: FStyle.getBTS(18)),
            const SizedBox(
              height: 10,
            ),
            const SizedBox(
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
    _countdown.cancel();
    account.dispose();
    password.dispose();
    agree.dispose();
    eye.dispose();
    lang.dispose();
    isPwdLogin.dispose();
    sendText.dispose();
    code.dispose();
    selectZone.dispose();
    zoneList.dispose();
    super.dispose();
  }
}
