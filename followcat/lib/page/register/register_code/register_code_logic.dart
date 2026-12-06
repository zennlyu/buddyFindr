import 'package:followcat/data/auth_controller.dart';
import 'package:followcat/model/user_token.dart';
import 'package:followcat/model/zone_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/foundation.dart';
import 'package:followcat/data/app_controller.dart';
import 'package:followcat/util/nav.dart';

class RegisterCodeLogic extends AppController {
  final ValueNotifier<ZoneInfo> zoneInfo = ValueNotifier<ZoneInfo>(ZoneInfo());
  final ValueNotifier<String> phone = ValueNotifier<String>('');
  final ValueNotifier<String> email = ValueNotifier<String>('');
  final ValueNotifier<String> code = ValueNotifier<String>('');
  @override
  void dispose() {
    zoneInfo.dispose();
    phone.dispose();
    email.dispose();
    code.dispose();
    super.dispose();
  }

  @override
  void onInit() {
    final args = Nav.arguments;
    if (args is Map) {
      zoneInfo.value = args['zone'];
      phone.value = args['phone'] ?? '';
      email.value = args['email'] ?? '';
    }
    super.onInit();
  }

  input(v) {
    code.value = v;
  }

  next() async {
    //FRoute.push(FRoute.account,arguments: {'isNew':true});
    if (FUtil.isNotEmptyString(phone.value)) {
      //手机注册
      await FComposer.compose<UserToken>(
          FService.smsLogin(phone.value, zoneInfo.value.country, code.value),
          FRequestCallback(onSuccess: (data) async {
            await AuthController().loginAfter(data);
          }, parse: (data) {
            return UserToken.fromJson(data);
          }));
    } else {
      // await FComposer.compose<UserToken>(
      //     FService.emailRegister(email.value, code.value),
      //     FRequestCallback(onSuccess: (data) async {
      //       await AuthController().loginAfter(data);
      //     }, parse: (data) {
      //       return UserToken.fromJson(data);
      //     })
      // );
    }
  }

  send() async {
    //发送短信
    if (FUtil.isNotEmptyString(phone.value)) {
      await FComposer.compose(
          FService.smsSend(phone.value, zoneInfo.value.country),
          FRequestCallback(
              onSuccess: (d) {},
              parse: (data) {
                return data;
              }));
    } else {
      await FComposer.compose(
          FService.emailRegisterSendCode(email.value),
          FRequestCallback(
              onSuccess: (d) {},
              parse: (data) {
                return data;
              }));
    }
  }
}
