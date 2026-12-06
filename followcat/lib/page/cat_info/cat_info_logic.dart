import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/util/weight_options.dart';
import 'package:followcat/model/pet_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/material.dart';
import 'package:followcat/common/language.dart';
import 'package:followcat/data/app_controller.dart';
import 'package:followcat/util/nav.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/breed_catalog.dart';
import 'package:followcat/data/session_store.dart';
import 'package:followcat/data/pet_store.dart';

class CatInfoLogic extends AppController {
  final ValueNotifier<String> name = ValueNotifier<String>('');
  final ValueNotifier<String> birthday = ValueNotifier<String>('');

  // var gender = ''.obs;
  final ValueNotifier<String> breeds = ValueNotifier<String>('');
  final ValueNotifier<String> weight = ValueNotifier<String>('');
  final ValueNotifier<String> url = ValueNotifier<String>('');
  final ValueNotifier<String> weightCompany = ValueNotifier<String>('');
  final ValueNotifier<int> genderInt = ValueNotifier<int>(0);
  final ValueNotifier<bool> spayed = ValueNotifier<bool>(false);

  List<String> genderList = ['male', 'female', 'spay'];

  final ValueNotifier<List<String>> breedList =
      ValueNotifier<List<String>>(<String>[]);
  final ValueNotifier<List<String>> weightList =
      ValueNotifier<List<String>>(<String>[]);

  TextEditingController controller = TextEditingController();
  TextEditingController weightController = TextEditingController();
  String petType = PetType.cat;

  inputEvent(InfoType type, value) {
    AppLog.d('type = $type, value = $value');
    switch (type) {
      case InfoType.name:
        name.value = value;
        break;
      case InfoType.birthday:
        birthday.value = value;
        break;
      case InfoType.gender:
        // gender.value = value;
        break;
      case InfoType.breeds:
        breeds.value = value;
        break;
      case InfoType.weight:
        weight.value = value;
        break;
      case InfoType.url:
        url.value = value;
        break;
    }
    update();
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

  next() async {
    if (FUtil.isEmptyString(name.value)) {
      FTips.toast('${'Please Enter'.tr} ${'Name'.tr}');
      return;
    }
    if (FUtil.isEmptyString(birthday.value)) {
      FTips.toast('${'Please Select'.tr} ${'Birthday'.tr}');

      return;
    }
    // if(FUtil.isEmptyString(gender.value)){
    //   FTips.toast('${'Please Select'.tr} ${'Gender'.tr}');
    //   return;
    // }
    if (FUtil.isEmptyString(breeds.value)) {
      FTips.toast('${'Please Select'.tr} ${'Breeds'.tr}');

      return;
    }
    if (FUtil.isEmptyString(weight.value)) {
      FTips.toast('${'Please Enter'.tr} ${'Weight'.tr}');
      return;
    }
    if (FUtil.isEmptyString(url.value)) {
      FTips.toast('Please Upload Avatar'.tr);
      return;
    }

    int postGender =
        spayed.value ? (genderInt.value == 1 ? 3 : 4) : genderInt.value;
    PetInfo petInfo = PetInfo(
        name: name.value,
        weight: FUtil.uploadPetWeight(weight.value),
        birthday: birthday.value,
        gender: postGender,
        avt: url.value,
        breedId: BreedCatalog().breedId(petType != PetType.cat, breeds.value),
        family: petType == PetType.cat ? 1 : 2);
    await FComposer.compose(
        FService.addPets(petInfo.toUpdateJson()),
        FRequestCallback(onSuccess: (data) async {
          petInfo.petId = data['petId'];
          await PetStore().loadPets();
          PetStore().setDefaultPetInfo(petInfo);
          final args = Nav.arguments;
          if (args is Map && args['form'] == FRoute.home) {
            Nav.back();
          } else {
            FRoute.offAndToNamed(FRoute.pair, arguments: {
              'petId': petInfo.petId,
              'nextRoute': FRoute.pairWifiFirst,
            });
          }
        }, parse: (data) {
          return data;
        }));
  }

  setGender(int genderValue) {
    genderInt.value = genderValue;
    update();
  }

  setSpayed(bool isSpayed) {
    spayed.value = isSpayed;
  }

  @override
  @override
  void dispose() {
    name.dispose();
    birthday.dispose();
    breeds.dispose();
    weight.dispose();
    url.dispose();
    weightCompany.dispose();
    genderInt.dispose();
    spayed.dispose();
    breedList.dispose();
    weightList.dispose();
    super.dispose();
  }

  @override
  void onInit() async {
    weightCompany.value = SessionStore().confInfo.weightCompany;
    final args = Nav.arguments;
    if (args is Map) {
      petType = args['petType'] ?? PetType.cat;
    }
    breedList.value = petType == PetType.cat
        ? (BreedCatalog().info.cat ?? <String>[])
        : (BreedCatalog().info.dog ?? <String>[]);

    weightList.value = WeightOptions.forPet(isDog: petType != PetType.cat);
    update();
    super.onInit();
  }
}

class PetType {
  static String cat = 'cat'; //默认是猫
  static String dog = 'dog';
}

enum InfoType {
  name,
  birthday,
  gender,
  breeds,
  weight,
  url,
}
