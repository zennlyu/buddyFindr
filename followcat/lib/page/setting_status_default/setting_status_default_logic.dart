import 'package:followcat/data/app_state.dart';
import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/model/pet_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/f_util.dart';
import 'package:flutter/material.dart';
import 'package:followcat/common/language.dart';
import 'package:followcat/data/app_controller.dart';
import 'package:followcat/util/nav.dart';
import 'dart:async';

import 'package:flutter/material.dart' hide Image;
import 'package:followcat/core/event_bus.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/breed_catalog.dart';
import 'package:followcat/data/pet_store.dart';
import 'package:followcat/core/subscriptions.dart';

class SettingStatusDefaultLogic extends AppController with SubscriptionTracker {
  final ValueNotifier<String> name = ValueNotifier<String>('');
  final ValueNotifier<String> birthday = ValueNotifier<String>('');
  final ValueNotifier<String> gender = ValueNotifier<String>('');
  final ValueNotifier<String> breeds = ValueNotifier<String>('');
  final ValueNotifier<String> weight = ValueNotifier<String>('');
  final ValueNotifier<String> status = ValueNotifier<String>('');
  final ValueNotifier<String> weightCompany = ValueNotifier<String>('');
  final ValueNotifier<String> url = ValueNotifier<String>('');
  TextEditingController controller = TextEditingController();
  TextEditingController statusController = TextEditingController();

  TextEditingController weightController = TextEditingController();
  final ValueNotifier<List<String>> breedList =
      ValueNotifier<List<String>>(<String>[]);
  final ValueNotifier<List<String>> weightList =
      ValueNotifier<List<String>>(<String>[]);

  var petId = PetStore().defaultPetInfo.petId;

  PetInfo petInfo = PetInfo();
  List<String> genderList = ['Male', 'Female', 'Spay'];
  List<String> catNames = [];

  int? percent;

  Future getBatteryPercentage(CollarInfo item) async {
    percent = await FComposer.compose(FService.particularCollar(item.cid),
        FRequestCallback(
      parse: (data) {
        // AppLog.d("电池的电量是: " + data['battery'].toString());
        return data['battery'];
      },
    ));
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
    AppLog.d('type = $type, value = $value');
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
    AppLog.d('ok');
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
        breedId: BreedCatalog().breedId(petInfo.isDog, breeds.value),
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
          await PetStore().loadPets();
          eventBus.fire(UpdatePetInfoEvent());
          // PetStore().setDefaultPetInfo(PetStore().defaultPetInfo);
          Nav.back(status.value);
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

  @override
  void onInit() async {
    bind(eventBus.on<SwitchPetChatEvent>(), (event) async {
      AppState().notifyAppChanged();
    });
    bind(eventBus.on<UpdateFrequencyEvent>(), (event) async {
      AppLog.d("UpdateFrequencyEvent called");
      update();
    });
    getBatteryPercentage(PetStore().defaultCollarInfo).then(
      (value) => super.onInit(),
    );
    bind(eventBus.on<UpdateBatteryPercent>(), (event) async {
      percent = event.battery;
      AppLog.d("Place Page: $percent");
      AppState().notifyAppChanged();
    });
    bind(eventBus.on<UpdateCollarListEvent>(), (event) async {
      update();
    });
  }

  @override
  void dispose() {
    name.dispose();
    birthday.dispose();
    gender.dispose();
    breeds.dispose();
    weight.dispose();
    status.dispose();
    weightCompany.dispose();
    url.dispose();
    breedList.dispose();
    weightList.dispose();
    super.dispose();
  }

  @override
  void onClose() {
    cancelAll();
    super.onClose();
  }
}

enum DetailType { name, birthday, gender, breeds, weight, status, url }
