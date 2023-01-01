import 'dart:io';

import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/data/base_data.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/breed_info.dart';
import 'package:followcat/model/pet_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/util/f_util.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

class CatInfoLogic extends GetxController {
  var name = ''.obs;
  var birthday = ''.obs;

  // var gender = ''.obs;
  var breeds = ''.obs;
  var weight = ''.obs;
  var url = ''.obs;
  var weightCompany = ''.obs;
  var genderInt = 0.obs;
  var spayed = false.obs;

  List<String> genderList = ['male', 'female', 'spay'];

  var breedList = <String>[].obs;
  var weightList = <String>[].obs;

  TextEditingController controller = TextEditingController();
  TextEditingController weightController = TextEditingController();
  String petType = PetType.cat;

  inputEvent(InfoType type, value) {
    print('type = $type, value = $value');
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
        weight:FUtil.uploadPetWeight(weight.value),
        birthday: birthday.value,
        gender: postGender,
        avt: url.value,
        breed_id:
            BaseData().getPetBreedId(petType != PetType.cat, breeds.value),
        family: petType == PetType.cat ? 1 : 2);
    await FComposer.compose(
        FService.addPets(petInfo.toUpdateJson()),
        FRequestCallback(onSuccess: (data) async {
          petInfo.petId = data['petId'];
          await UserData().updatePetInfoList();
          UserData().setDefaultPetInfo(petInfo);
          if (Get.arguments != null && Get.arguments['form'] == FRoute.home) {
            Get.back();
          } else {
            FRoute.offAndToNamed(FRoute.pairFirst, arguments: {'petId': petInfo.petId});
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
  void onInit() async {
    weightCompany.value = UserData().confInfo.weightCompany;
    if (Get.arguments != null)
      petType = Get.arguments['petType'] ?? PetType.cat;
    breedList.value = petType == PetType.cat
        ? BaseData().breedInfo.cat
        : BaseData().breedInfo.dog;

    weightList.value = petType == PetType.cat ? PetInfo().catWightList: PetInfo().dogWightList;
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
