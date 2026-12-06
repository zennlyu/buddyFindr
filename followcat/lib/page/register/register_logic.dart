import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/model/zone_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';
import 'package:flutter/material.dart';
import 'package:followcat/common/language.dart';
import 'package:followcat/data/app_controller.dart';

class RegisterLogic extends AppController {
  final ValueNotifier<RegisterType> registerType =
      ValueNotifier<RegisterType>(RegisterType.email);
  final ValueNotifier<String> phoneText = ValueNotifier<String>('');
  final ValueNotifier<String> emailText = ValueNotifier<String>('');
  @override
  void dispose() {
    registerType.dispose();
    phoneText.dispose();
    emailText.dispose();
    zoneList.dispose();
    selectZone.dispose();
    lang.dispose();
    super.dispose();
  }

  TextEditingController controller = TextEditingController();
  TextEditingController controllerEmail = TextEditingController();

  final ValueNotifier<List<ZoneInfo>> zoneList =
      ValueNotifier<List<ZoneInfo>>(<ZoneInfo>[]);
  final ValueNotifier<ZoneInfo> selectZone =
      ValueNotifier<ZoneInfo>(ZoneInfo());
  final ValueNotifier<String> lang = ValueNotifier<String>('');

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

  // type switch
  selectType(RegisterType v) {}

  // input field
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
    // send SMS
    if (registerType.value == RegisterType.phone) {
      if (FUtil.isEmptyString(phoneText.value)) {
        FTips.toast('Please Input Phone Number'.tr);
        return;
      }
      FTips.toast('Feature not available yet'.tr);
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
              if (d) {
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
