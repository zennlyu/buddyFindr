import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/data/base_data.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/model/pet_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/page/setting/setting_page.dart';
import 'package:followcat/page/setting_status_default/setting_status_default_page.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/f_util.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'dart:ui';

import 'package:followcat/model/pic_info.dart';
import 'package:flutter/material.dart' hide Image;
import 'package:flutter/services.dart';

import '../../main.dart';


class SettingStatusDefaultLogic extends GetxController {
  var picInfo = PicInfo().obs; //抓拍图片
  Timer pngTimer;
  int pngTimerNum = 0;

  var name = ''.obs;
  var birthday = ''.obs;
  var gender = ''.obs;
  var breeds = ''.obs;
  var weight = ''.obs;
  var status = ''.obs;
  var weightCompany = ''.obs;
  var url = ''.obs;
  TextEditingController controller = TextEditingController();
  TextEditingController statusController = TextEditingController();

  TextEditingController weightController = TextEditingController();
  var breedList = <String>[].obs;
  var weightList = <String>[].obs;

  var petId = UserData().defaultPetInfo.petId;

  PetInfo petInfo = PetInfo();
  List<String> genderList = ['Male', 'Female', 'Spay'];
  List<String> catNames = [];

  var percent;

  Future getBatteryPercentage(CollarInfo item) async {
    percent = await FComposer.compose(
        FService.particularCollar(item.cid),
        FRequestCallback(
          parse: (data) {
            // print("电池的电量是: " + data['battery'].toString());
            return data['battery'];
          },
        )
    );
  }

  updateBattery(CollarInfo item) async {
    try {
      FLoading.show();
      await FComposer.compose(
          FService.battery(item.cid),
          FRequestCallback(
              onSuccess: (data) async {},
              parse: (data) {
                return data;
              }));
      FLoading.dismiss();
    } catch (e) {
      FLoading.dismiss();
    }
  }

  inputEvent(DetailType type, value) {
    print('type = $type, value = $value');
    switch (type) {
      case DetailType.name:
        name.value = value;
        break;
      case DetailType.birthday:
        birthday.value = value;
        break;
      case DetailType.gender:
        gender.value = value;
        break;
      case DetailType.breeds:
        breeds.value = value;
        break;
      case DetailType.weight:
        weight.value = value;
        break;
      case DetailType.url:
        url.value = value;
        break;
      case DetailType.status:
        status.value = value;
        break;
    }
  }

  cleanName() {
    controller.clear();
    name.value = '';
    update();
  }

  cleanWeight() {
    weightController.clear();
    weight.value = '';
    update();
  }

  ok() async {
    print('ok');
    if (FUtil.isEmptyString(name.value)) {
      FTips.toast('${'Please Enter'.tr} ${'Name'.tr}');
      return;
    }
    if (FUtil.isEmptyString(birthday.value)) {
      FTips.toast('${'Please Select'.tr} ${'Birthday'.tr}');
      return;
    }
    if (FUtil.isEmptyString(gender.value)) {
      FTips.toast('${'Please Select'.tr} ${'Gender'.tr}');

      return;
    }
    if (FUtil.isEmptyString(breeds.value)) {
      FTips.toast('${'Please Select'.tr} ${'Breeds'.tr}');

      return;
    }
    if (FUtil.isEmptyString(weight.value)) {
      FTips.toast('${'Please Enter'.tr} ${'Weight'.tr}');
      return;
    }
    if (FUtil.isEmptyString(weight.value)) {
      FTips.toast('${'Please Enter'.tr} ${'Status'.tr}');
      return;
    }
    FLoading.show();
    PetInfo newPetInfo = PetInfo(
        name: name.value,
        weight: weight.value,
        birthday: birthday.value,
        gender: genderList.indexOf(gender.value) + 1,
        avt: url.value,
        breed_id:BaseData().getPetBreedId(petInfo.isDog,breeds.value),
        cert: petInfo.cert,
        status: status.value);
    if (status.value != petInfo.status) {
      await FComposer.compose(
          FService.updatePetStatus(petInfo.petId, status.value),
          FRequestCallback(parse: (data) {
        return data;
      }));
    }
    await FComposer.compose(
        FService.updatePetInfo(petInfo.petId, newPetInfo.toUpdateJson()),
        FRequestCallback(onSuccess: (data) async {
          await UserData().updatePetInfoList();
          eventBus.fire(UpdatePetInfoEvent());
          // UserData().setDefaultPetInfo(UserData().defaultPetInfo);
          Get.back(result: status.value);
        }, parse: (data) {
          return data;
        }, onComplete: (s) {
          FLoading.dismiss();
        }));
  }

  setMode(CollarInfo item, int mode) async {
    FLoading.show();
    await FComposer.compose(
        FService.collarMode(item.cid, mode),
        FRequestCallback(onSuccess: (data) async {
          item.mode = mode;
          update();
        }, parse: (data) {
          return data;
        }));
    FLoading.dismiss();
  }

  //拍照
  snapshot({flash}) async {
    if (pngTimer != null) {
      return;
    }
    picInfo.value = PicInfo();
    try {
      FLoading.show();
      String picId = await FComposer.compose(
          FService.snapshot(UserData().defaultCollarInfo.cid, flash: flash),
          FRequestCallback(
              onSuccess: (data) async {},
              parse: (data) {
                if (data != null) return data['picId'];
                return null;
              }));
      if (picId != null) {
        pngTimer?.cancel();
        pngTimer = null;
        pngTimerNum = 0;
        await Future.delayed(Duration(seconds: 4), () async {
          pngTimer = Timer.periodic(Duration(seconds: 2), (timer) async {
            if (pngTimerNum < 8 && FUtil.isEmptyString(picInfo.value?.path)) {
              pngTimerNum += 2;
              picInfo.value = await FComposer.compose<PicInfo>(
                  FService.getPic(picId),
                  FRequestCallback(
                      onSuccess: (data) async {},
                      showNetworkErrorToast: false,
                      parse: (data) {
                        return PicInfo.fromJson(data);
                      })) ??
                  PicInfo();
            } else {
              print(
                  '拍照到获取到照片时间 = ${pngTimerNum + 4}秒 picInfo = ${FUtil.isEmptyString(picInfo.value?.path) ? '获取不到照片' : '获取到照片'}');
              if (FUtil.isEmptyString(picInfo.value?.path)) {
                FTips.toast('Photo taking failed'.tr);
              }
              FLoading.dismiss();
              pngTimer?.cancel();
              pngTimer = null;
              pngTimerNum = 0;
            }
          });
          update();
        });
      }
    } catch (e) {}
  }

  @override
  void onInit() async {
    eventBus.on<SwitchPetChatEvent>().listen((event) async {
      Get.appUpdate();
    });
    eventBus.on<UpdateFrequencyEvent>().listen((event) async {
      print("UpdateFrequencyEvent called");
      update();
    });
    getBatteryPercentage(UserData().defaultCollarInfo).then((value) => super.onInit(),);
    eventBus.on<UpdateBatteryPercent>().listen((event) async {
      percent = event.battery;
      print("Place Page: ${percent}");
      Get.appUpdate();
    });
    eventBus.on<UpdateCollarListEvent>().listen((event) async {
      update();
    });
  }
}

enum DetailType { name, birthday, gender, breeds, weight, status, url }