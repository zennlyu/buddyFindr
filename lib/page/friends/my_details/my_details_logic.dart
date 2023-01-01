import 'package:flutter/cupertino.dart';
import 'package:followcat/model/gps_info.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:image_picker/image_picker.dart';

import '../../../base_widget/chat_bottom_sheet.dart';
import '../../../base_widget/f_tips.dart';
import '../../../base_widget/take_picture_bottom_sheet.dart';
import '../../../data/user_data.dart';
import '../../../main.dart';
import '../../../model/pet_info.dart';
import '../../../model/user_pet.dart';
import '../../../network/composer/f_composer.dart';
import '../../../network/composer/f_request_callback.dart';
import '../../../network/service/f_service.dart';
import '../../../util/event_bus_action.dart';

class MyDetailPageLogic extends GetxController {
  var petInfo = PetInfo().obs;
  var petList = <UserPet>[].obs;
  var isFollow = false.obs;
  var friendPetId = ''.obs;
  var userId = ''.obs;
  var selectedPetInfoAddress = ''.obs;
  var petPhotos = [].obs;

  var status = ''.obs;

  @override
  void onInit() async {
    initData();
    super.onInit();
  }

  Future getMultiImages(int index) async {
    final List<XFile> selectedImages = await ImagePicker().pickMultiImage();
    if (selectedImages.isNotEmpty) {
      String filePath =
          await TakePictureBottomSheet().cropImage(selectedImages.last.path);
      if (selectedImages.isNotEmpty) {
        if (index == petPhotos.length || petPhotos.isEmpty) {
          petPhotos.add(XFile(filePath));
        } else {
          petPhotos[index] = XFile(filePath);
        }
        update();
      } else {
        print("No images selected");
      };
    }
  }

  addressGeocoder(String petId) async {
    GPSInfo gpsInfo = await FComposer.compose(FService.myCatGps(petId),
        FRequestCallback(parse: (data) {
      return GPSInfo.fromJson(data);
    }));

    List<Placemark> placemarks = await placemarkFromCoordinates(
        double.parse("${gpsInfo.gps.la ?? "0.0"}"),
        double.parse("${gpsInfo.gps.lo ?? "0.0"}"),
        localeIdentifier: "en");
    if (placemarks.isNotEmpty)
      (selectedPetInfoAddress.value =
          '${placemarks.first.name}, ${placemarks.first.administrativeArea}');
  }

  initData() async {
    FLoading.show();
    friendPetId.value = Get.arguments['petId'];
    userId.value = Get.arguments['userId'];
    isFollow.value = Get.arguments['follow'] == 1;
    petInfo.value =
        await FComposer.compose<PetInfo>(FService.petInfo(friendPetId.value),
                FRequestCallback(parse: (data) {
              return PetInfo.fromJson(data);
            })) ??
            PetInfo();
    petPhotos.value = petInfo.value.photos;
    status.value = petInfo.value.status;
    addressGeocoder(friendPetId.value);
    FLoading.dismiss();
    update();
  }

  pushPageImagePath() {
    List path = [];
    petPhotos.forEach((element) {
      if (element is XFile) {
        path.add(element.path);
      } else {
        path.add(element);
      }
    });
    return path;
  }

  changeState(String stas) async {
    if (stas != petInfo.value.status) {
      await FComposer.compose(
          FService.updatePetStatus(petInfo.value.petId, stas),
          FRequestCallback(onSuccess: (data) async {
            status.value = stas;
            await UserData().updatePetInfoList();
            eventBus.fire(UpdatePetInfoEvent());
          }, parse: (data) {
            return data;
          }));
    }
  }

  save() async {
    FLoading.show();
    var photos = petPhotos;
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
        String url = await FService.updateLostPet(photos[index].path);
        photos[index] = url;
      }
    }

    PetInfo newPetInfo = petInfo.value;
    newPetInfo.photos = petPhotos;

    await FComposer.compose(
        FService.updatePetInfo(petInfo.value.petId, newPetInfo.toUpdateJson()),
        FRequestCallback(onSuccess: (data) async {
          await UserData().updatePetInfoList();
          eventBus.fire(UpdatePetInfoEvent());
          // UserData().setDefaultPetInfo(UserData().defaultPetInfo);
          // Get.back(result: status.value);
        }, parse: (data) {
          return data;
        }, onComplete: (s) {
          FLoading.dismiss();
        }));
  }
}
