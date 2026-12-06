import 'package:followcat/model/gps_info.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter/foundation.dart';
import 'package:followcat/data/app_controller.dart';
import 'package:followcat/util/nav.dart';
import 'package:image_picker/image_picker.dart';

import '../../../base_widget/f_tips.dart';
import '../../../base_widget/take_picture_bottom_sheet.dart';
import 'package:followcat/core/event_bus.dart';
import '../../../model/pet_info.dart';
import '../../../model/user_pet.dart';
import '../../../network/composer/f_composer.dart';
import '../../../network/composer/f_request_callback.dart';
import '../../../network/service/f_service.dart';
import '../../../util/event_bus_action.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/pet_store.dart';

class MyDetailPageLogic extends AppController {
  final ValueNotifier<PetInfo> petInfo = ValueNotifier<PetInfo>(PetInfo());
  List<UserPet> petList = <UserPet>[];
  final ValueNotifier<bool> isFollow = ValueNotifier<bool>(false);
  final ValueNotifier<String> friendPetId = ValueNotifier<String>('');
  final ValueNotifier<String> userId = ValueNotifier<String>('');
  final ValueNotifier<String> selectedPetInfoAddress =
      ValueNotifier<String>('');
  final ValueNotifier<List<dynamic>> petPhotos =
      ValueNotifier<List<dynamic>>(<dynamic>[]);

  final ValueNotifier<String> status = ValueNotifier<String>('');

  @override
  void dispose() {
    petInfo.dispose();
    isFollow.dispose();
    friendPetId.dispose();
    userId.dispose();
    selectedPetInfoAddress.dispose();
    petPhotos.dispose();
    status.dispose();
    super.dispose();
  }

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
        if (index == petPhotos.value.length || petPhotos.value.isEmpty) {
          petPhotos.value.add(XFile(filePath));
        } else {
          petPhotos.value[index] = XFile(filePath);
        }
        update();
      } else {
        AppLog.d("No images selected");
      }
    }
  }

  addressGeocoder(String petId) async {
    GPSInfo gpsInfo = await FComposer.compose(FService.myCatGps(petId),
            FRequestCallback(parse: (data) {
          return GPSInfo.fromJson(data);
        })) ??
        GPSInfo();

    List<Placemark> placemarks = await placemarkFromCoordinates(
        double.parse("${gpsInfo.gps?.la ?? "0.0"}"),
        double.parse("${gpsInfo.gps?.lo ?? "0.0"}"),
        localeIdentifier: "en");
    if (placemarks.isNotEmpty) {
      (selectedPetInfoAddress.value =
          '${placemarks.first.name}, ${placemarks.first.administrativeArea}');
    }
  }

  initData() async {
    FLoading.show();
    final args = Nav.arguments;
    friendPetId.value = args is Map ? (args['petId'] ?? '') : '';
    userId.value = args is Map ? (args['userId'] ?? '') : '';
    isFollow.value = args is Map && args['follow'] == 1;
    petInfo.value =
        await FComposer.compose<PetInfo>(FService.petInfo(friendPetId.value),
                FRequestCallback(parse: (data) {
              return PetInfo.fromJson(data);
            })) ??
            PetInfo();
    petPhotos.value = petInfo.value.photos ?? <String>[];
    status.value = petInfo.value.status ?? '';
    addressGeocoder(friendPetId.value);
    FLoading.dismiss();
    update();
  }

  pushPageImagePath() {
    List path = [];
    for (var element in petPhotos.value) {
      if (element is XFile) {
        path.add(element.path);
      } else {
        path.add(element);
      }
    }
    return path;
  }

  changeState(String stas) async {
    if (stas != petInfo.value.status) {
      await FComposer.compose(
          FService.updatePetStatus(petInfo.value.petId, stas),
          FRequestCallback(onSuccess: (data) async {
            status.value = stas;
            await PetStore().loadPets();
            eventBus.fire(UpdatePetInfoEvent());
          }, parse: (data) {
            return data;
          }));
    }
  }

  save() async {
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

    PetInfo newPetInfo = petInfo.value;
    newPetInfo.photos = petPhotos.value.cast<String>();

    await FComposer.compose(
        FService.updatePetInfo(petInfo.value.petId, newPetInfo.toUpdateJson()),
        FRequestCallback(onSuccess: (data) async {
          await PetStore().loadPets();
          eventBus.fire(UpdatePetInfoEvent());
          // PetStore().setDefaultPetInfo(PetStore().defaultPetInfo);
          // Get.back(result: status.value);
        }, parse: (data) {
          return data;
        }, onComplete: (s) {
          FLoading.dismiss();
        }));
  }
}
