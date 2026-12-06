import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/util/weight_options.dart';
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
import 'package:image_picker/image_picker.dart';
import 'package:followcat/core/event_bus.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/breed_catalog.dart';
import 'package:followcat/data/session_store.dart';
import 'package:followcat/data/pet_store.dart';

class CatDetailLogic extends AppController {
  final ValueNotifier<String> name = ValueNotifier<String>('');
  final ValueNotifier<String> birthday = ValueNotifier<String>('');
  final ValueNotifier<int> gender = ValueNotifier<int>(1);
  final ValueNotifier<String> breeds = ValueNotifier<String>('');
  final ValueNotifier<String> weight = ValueNotifier<String>('');
  final ValueNotifier<String> status = ValueNotifier<String>('');
  final ValueNotifier<String> weightCompany = ValueNotifier<String>('');
  final ValueNotifier<String> url = ValueNotifier<String>('');
  final ValueNotifier<bool> spayed = ValueNotifier<bool>(false);
  final ValueNotifier<List<dynamic>> petPhotos =
      ValueNotifier<List<dynamic>>(<dynamic>[]);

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
    spayed.dispose();
    petPhotos.dispose();
    breedList.dispose();
    weightList.dispose();
    super.dispose();
  }

  TextEditingController controller = TextEditingController();
  TextEditingController statusController = TextEditingController();

  TextEditingController weightController = TextEditingController();
  final ValueNotifier<List<String>> breedList =
      ValueNotifier<List<String>>(<String>[]);
  final ValueNotifier<List<String>> weightList =
      ValueNotifier<List<String>>(<String>[]);

  String petId = '';
  PetInfo petInfo = PetInfo();
  List<String> genderList = ['Male', 'Female', 'Spay'];
  final multiPicker = ImagePicker();

  setSpayed(bool isSpayed) {
    spayed.value = isSpayed;
  }

  setGender(int g) {
    gender.value = g;
    update();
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

  Future getMultiImages(int index) async {
    final List<XFile> selectedImages = await multiPicker.pickMultiImage();
    if (selectedImages.isNotEmpty) {
      if (index == petPhotos.value.length || petPhotos.value.isEmpty) {
        petPhotos.value.add(selectedImages.last);
      } else {
        petPhotos.value[index] = selectedImages.last;
      }
      update();
    } else {
      AppLog.d("No images selected");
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
    // if (FUtil.isEmptyString(gender.value)) {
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
    if (FUtil.isEmptyString(weight.value)) {
      FTips.toast('${'Please Enter'.tr} ${'Status'.tr}');
      return;
    }
    FLoading.show();

    var photos = petPhotos.value;
    var index = [];
    if (photos.isNotEmpty) {
      for (var file in photos) {
        if (file is XFile) {
          index.add(photos.indexOf(file));
        }
      }
    }

    if (index.isNotEmpty) {
      for (int index in index) {
        final url = await FService.updateLostPet(photos[index].path);
        if (url != null) photos[index] = url;
      }
    }

    int postGender = spayed.value ? (gender.value == 1 ? 3 : 4) : gender.value;
    PetInfo newPetInfo = PetInfo(
        name: name.value,
        weight: FUtil.uploadPetWeight(weight.value),
        birthday: birthday.value,
        gender: postGender,
        avt: url.value,
        breedId: BreedCatalog().breedId(petInfo.isDog, breeds.value),
        cert: petInfo.cert,
        photos: photos,
        status: status.value);

    // if (status.value != petInfo.status) {
    //   await FComposer.compose(
    //       FService.updatePetStatus(petInfo.petId, status.value),
    //       FRequestCallback(parse: (data) {
    //     return data;
    //   }));
    // }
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

  @override
  void onInit() async {
    weightCompany.value = SessionStore().confInfo.weightCompany;
    petInfo = await FComposer.compose<PetInfo>(FService.petInfo(petId),
            FRequestCallback(parse: (data) {
          return PetInfo.fromJson(data);
        })) ??
        PetInfo();

    AppLog.d('petInfo = ${petInfo.toJson()}');
    weightList.value = WeightOptions.forPet(isDog: petInfo.isDog);
    name.value = petInfo.name!;
    controller.text = petInfo.name!;
    controller.selection = TextSelection.fromPosition(TextPosition(
        affinity: TextAffinity.downstream,
        offset: FUtil.isEmptyString(petInfo.name ?? "")
            ? 0
            : (petInfo.name ?? "").length));

    statusController.text = petInfo.status ?? "";
    statusController.selection = TextSelection.fromPosition(TextPosition(
        affinity: TextAffinity.downstream,
        offset: FUtil.isEmptyString(petInfo.status ?? "")
            ? 0
            : (petInfo.status ?? "").length));

    breeds.value = petInfo.breed ?? "";
    status.value = petInfo.status ?? "";
    birthday.value = petInfo.birthday ?? "";
    spayed.value = (petInfo.gender ?? 0) > 2;
    gender.value = (petInfo.gender ?? 0) > 2
        ? (petInfo.gender ?? 0) - 2
        : (petInfo.gender ?? 0);
    weight.value = FUtil.getPetWeight(petInfo.weight ?? "");
    petPhotos.value = petInfo.photos ?? [];
    weightController.text = weight.value;
    weightController.selection = TextSelection.fromPosition(TextPosition(
        affinity: TextAffinity.downstream,
        offset: FUtil.isEmptyString(weight.value) ? 0 : weight.value.length));
    url.value = petInfo.avt!;
    breedList.value = petInfo.isDog
        ? (BreedCatalog().info.dog ?? <String>[])
        : (BreedCatalog().info.cat ?? <String>[]);

    update();
    super.onInit();
  }
}

enum DetailType { name, birthday, gender, breeds, weight, status, url }
