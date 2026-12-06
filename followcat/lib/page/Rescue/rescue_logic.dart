import 'package:flutter/foundation.dart';
import 'package:followcat/data/app_controller.dart';

import 'package:followcat/core/event_bus.dart';
import '../../model/lost_pet_gps_info.dart';
import '../../network/composer/f_composer.dart';
import '../../network/composer/f_request_callback.dart';
import '../../network/service/f_service.dart';
import '../../util/event_bus_action.dart';
import '../../util/f_util.dart';
import 'package:followcat/core/subscriptions.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/social_store.dart';
import 'package:followcat/data/location_service.dart';

class RescueLogic extends AppController with SubscriptionTracker {
  @override
  @override
  void dispose() {
    currentType.dispose();
    mineList.dispose();
    saveList.dispose();
    super.dispose();
  }

  @override
  void onClose() {
    cancelAll();
    super.onClose();
  }

  final ValueNotifier<RescueType> currentType =
      ValueNotifier<RescueType>(RescueType.mine);

  setType(RescueType type) {
    currentType.value = type;
    update();
  }

  final ValueNotifier<List<LostPetGpsInfo>> mineList =
      ValueNotifier<List<LostPetGpsInfo>>(<LostPetGpsInfo>[]);
  final ValueNotifier<List<LostPetGpsInfo>> saveList =
      ValueNotifier<List<LostPetGpsInfo>>(<LostPetGpsInfo>[]);
  List get petList =>
      currentType.value == RescueType.mine ? mineList.value : saveList.value;

  @override
  void onInit() async {
    await getMineList();
    await getSaveList();
    bind(eventBus.on<UploadLostListMapPetEvent>(), (event) async {
      await getMineList();
      await getSaveList();
    });
    super.onInit();
  }

  getMineList() async {
    mineList.value = await FComposer.compose<List<LostPetGpsInfo>>(
            FService.getMineLostPet(), FRequestCallback(parse: (data) {
          return LostPetGpsInfo.listFromJson(data['list']);
        })) ??
        [];
    update();
  }

  getSaveList() async {
    saveList.value = await FComposer.compose<List<LostPetGpsInfo>>(
            FService.getLostCollection(), FRequestCallback(parse: (data) {
          return LostPetGpsInfo.listFromJson(data['list']);
        })) ??
        [];
    update();
  }

  getDistance(num la, num lo) {
    return FUtil.getDistanceUnit(
        la, lo, LocationService().latitude, LocationService().longitude);
  }

  changeItemStatus(String petId, int status) async {
    await FComposer.compose(
        FService.changeLostPetStatus(petId, status),
        FRequestCallback(onSuccess: (data) async {
          // var peGpsInfo = mineList.firstWhere((element) =>  element.petId == petId);
          // peGpsInfo.is_lost = status == 0? 1:0;
          getMineList();
          eventBus.fire(UploadLostListMapPetEvent());
          AppLog.d("2222222222222222222");
          AppLog.d(data);
          // update();
          // Get.back(
        }, parse: (data) {
          return data;
        }));
  }

  deletedLostInfo(petId) async {
    await FComposer.compose(
        FService.delectedLostPet(petId),
        FRequestCallback(onSuccess: (data) async {
          getMineList();
          // FTips.toast("Delete the success");success
          AppLog.d(data);
        }, parse: (data) {
          return data;
        }));
  }

  //关注
  focusLostInfo(String petId) async {
    await FComposer.compose(
        FService.cancelCollection(petId),
        FRequestCallback(onSuccess: (d) {
          getSaveList();
          SocialStore().savedLostPetIds.remove(petId);
        }, parse: (data) {
          return data;
        }));
  }
}

enum RescueType { mine, saved }
