import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/user_token.dart';
import 'package:followcat/model/zone_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';

import 'package:get/get.dart';

class RegisterCodeLogic extends GetxController {
  var zoneInfo = ZoneInfo().obs;
  var phone = ''.obs;
  var email = ''.obs;
  var code = ''.obs;
  @override
  void onInit() {
    zoneInfo.value = Get.arguments['zone'];
    phone.value = Get.arguments['phone'];
    email.value = Get.arguments['email'];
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
            await UserData().loginAfter(data);
          }, parse: (data) {
            return UserToken.fromJson(data);
          }));
    } else {
      // await FComposer.compose<UserToken>(
      //     FService.emailRegister(email.value, code.value),
      //     FRequestCallback(onSuccess: (data) async {
      //       await UserData().loginAfter(data);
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
