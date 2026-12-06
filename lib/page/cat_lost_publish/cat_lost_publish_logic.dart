import 'package:followcat/model/pet_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../model/lost_pet_detail_info.dart';
import '../../model/zone_info.dart';
import '../../util/f_util.dart';
import 'package:followcat/data/pet_store.dart';

class CatLostItemLogic extends GetxController {
  var editMode = false;
  var avt = "".obs;
  var name = "".obs;
  var reward = 0.obs;
  var photos = [].obs;
  var shareTrack = 1.obs;
  var lostTs = 1.obs;
  String petId = '';

  var lostPetInfo = LostPet().obs;

  var lostDate = "Please select a date".obs;
  var lostPlace = "Please select a place".obs;

  var selectZone = ZoneInfo().obs;
  var zoneList = <ZoneInfo>[].obs;
  PetInfo get selectPetInfo =>
      PetStore().petInfoList.firstWhere((element) => element.petId == petId);

  @override
  onInit() async {
    if (Get.arguments != null) {
      lostPetInfo.value = Get.arguments['lost'];
      selectZone.value = ZoneInfo(country: "", zone: lostPetInfo.value.zone);
      editMode = true;
    }

    zoneList.value = await FComposer.compose<List<ZoneInfo>>(FService.zones(),
            FRequestCallback(parse: (data) {
          return ZoneInfo.listFromJson(data['list']);
        })) ??
        <ZoneInfo>[];
    if (FUtil.isNotEmptyList(zoneList)) {
      if (selectZone.value.country == null && selectZone.value.zone == null) {
        selectZone.value = zoneList[0];
      }
    }

    super.onInit();
  }

  updateLostPetInfo(TextEditingController controller, Function imagesCallBack) {
    avt.value = selectPetInfo.avt!;
    controller.text = selectPetInfo.name!;
    imagesCallBack(selectPetInfo.photos);
  }

  changeZone(ZoneInfo info) {
    selectZone.value = info;
  }

  /// Uploads new local photos and keeps existing URL strings, once each.
  Future<List<dynamic>> uploadLostPhotos(List<dynamic> photos) async {
    final out = <dynamic>[];
    for (final item in photos) {
      if (item is XFile) {
        final url = await FService.updateLostPet(item.path);
        if (url != null) out.add(url);
      } else if (item is String && item.isNotEmpty) {
        out.add(item);
      }
    }
    return out;
  }

  /// Publishes the lost-pet record. Returns true when the envelope succeeded.
  Future<bool> postLost(Map<String, dynamic> data) async {
    final result = await FComposer.compose(
        FService.postLost(data), FRequestCallback(parse: (data) => data));
    return result != null;
  }
}
