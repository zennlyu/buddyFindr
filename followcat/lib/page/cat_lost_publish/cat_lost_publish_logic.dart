import 'package:followcat/model/pet_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/data/app_controller.dart';
import 'package:followcat/util/nav.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../model/lost_pet_detail_info.dart';
import '../../model/zone_info.dart';
import '../../util/f_util.dart';
import 'package:followcat/data/pet_store.dart';

class CatLostItemLogic extends AppController {
  var editMode = false;
  final ValueNotifier<String> avt = ValueNotifier<String>('');
  final ValueNotifier<int> reward = ValueNotifier<int>(0);
  String petId = '';

  final ValueNotifier<LostPet> lostPetInfo = ValueNotifier<LostPet>(LostPet());

  final ValueNotifier<String> lostDate =
      ValueNotifier<String>('Please select a date');
  final ValueNotifier<String> lostPlace =
      ValueNotifier<String>('Please select a place');

  final ValueNotifier<ZoneInfo> selectZone =
      ValueNotifier<ZoneInfo>(ZoneInfo());
  final ValueNotifier<List<ZoneInfo>> zoneList =
      ValueNotifier<List<ZoneInfo>>(<ZoneInfo>[]);
  PetInfo get selectPetInfo =>
      PetStore().petInfoList.firstWhere((element) => element.petId == petId);

  @override
  void dispose() {
    avt.dispose();
    reward.dispose();
    lostPetInfo.dispose();
    lostDate.dispose();
    lostPlace.dispose();
    selectZone.dispose();
    zoneList.dispose();
    super.dispose();
  }

  @override
  onInit() async {
    final args = Nav.arguments;
    if (args is Map) {
      lostPetInfo.value = args['lost'];
      selectZone.value = ZoneInfo(country: "", zone: lostPetInfo.value.zone);
      editMode = true;
    }

    zoneList.value = await FComposer.compose<List<ZoneInfo>>(FService.zones(),
            FRequestCallback(parse: (data) {
          return ZoneInfo.listFromJson(data['list']);
        })) ??
        <ZoneInfo>[];
    if (FUtil.isNotEmptyList(zoneList.value)) {
      if (selectZone.value.country == null && selectZone.value.zone == null) {
        selectZone.value = zoneList.value[0];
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
