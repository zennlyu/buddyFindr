import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/model/zone_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RegisterLogic extends GetxController {
  var registerType = RegisterType.email.obs;
  var phoneText = ''.obs;
  var emailText = ''.obs;
  TextEditingController controller = TextEditingController();
  TextEditingController controllerEmail = TextEditingController();

  var zoneList = <ZoneInfo>[].obs;
  var selectZone = ZoneInfo().obs;
  var lang = ''.obs;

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

  //类型切换
  selectType(RegisterType v) {
    return;
    if (v == RegisterType.phone) {
      controller.text = phoneText.value;
    } else {
      controller.text = emailText.value;
    }
    controller.selection = TextSelection.fromPosition(TextPosition(
        affinity: TextAffinity.downstream,
        offset: controller.text == "" ? 0 : controller.text.length));

    registerType.value = v;
  }

  //输入框
  input(v) {
    if (registerType.value == RegisterType.phone) {
      phoneText.value = v;
    } else {

      emailText.value = v;
    }
  }

  changeZone(ZoneInfo info) {
    selectZone.value = info;
  }

  sign() async {
    //发送短信
    if (registerType.value == RegisterType.phone) {
      if (FUtil.isEmptyString(phoneText.value)) {

        FTips.toast('Please Input Phone Number'.tr);
        return;
      }
      FTips.toast('接口暂未开放完成');
      FRoute.push(FRoute.registerCode,
          arguments: {'zone': selectZone.value, 'phone': phoneText.value},
          result: (r) {
        if (r != null) {

          phoneText.value = '';
          controller.clear();
          registerType.value = RegisterType.email;
        }
      });
      return;
      await FComposer.compose(
          FService.smsSend(phoneText.value, selectZone.value.country),
          FRequestCallback(onSuccess: (d) {
            FRoute.push(FRoute.registerCode, arguments: {
              'zone': selectZone.value,
              'phone': phoneText.value
            });
          }, parse: (data) {
            return data;
          }));
    } else {
      if (FUtil.isEmptyString(emailText.value)) {

        FTips.toast('Please Input Email'.tr);
        return;
      }
      try {
        FLoading.show();
        await FComposer.compose(
            FService.checkEmail(emailText.value),
            FRequestCallback(onSuccess: (data) async {
              await FComposer.compose(
                  FService.emailRegisterSendCode(emailText.value),
                  FRequestCallback(onSuccess: (data) async {
                    FRoute.push(FRoute.registerCode, arguments: {
                      'zone': selectZone.value,
                      'email': emailText.value
                    }, result: (r) {
                      if (r != null) {

                        emailText.value = '';
                        controllerEmail.clear();
                        registerType.value = RegisterType.phone;
                      }
                    });
                  }, parse: (data) {
                    return data;
                  }, onComplete: (d) {

                    FLoading.dismiss();
                  }));
            }, parse: (data) {
              return data;
            }, onComplete: (d) {
              if (!d) {

                FLoading.dismiss();
              }
            }));
      } catch (e) {
        FLoading.dismiss();
      }
    }
  }
}

enum RegisterType { phone, email }

