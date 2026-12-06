import 'package:flutter/cupertino.dart';
import 'package:followcat/model/gps_info.dart';
import 'package:geocoding/geocoding.dart';
import 'package:followcat/compat/getx_shim.dart';

import 'package:followcat/page/chat/chat_bottom_sheet.dart';
import '../../base_widget/f_tips.dart';
import '../../model/pet_info.dart';
import '../../network/composer/f_composer.dart';
import '../../network/composer/f_request_callback.dart';
import '../../network/service/f_service.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/social_store.dart';

class CatFriendsDetailLogic extends GetxController {
  var petInfo = PetInfo().obs;

  var isFollow = false.obs;
  var friendPetId = ''.obs;
  var userId = ''.obs;
  var selectedPetInfoAddress = ''.obs;

  @override
  void onInit() async {
    AppLog.d("====================================>创建详情页");
    initData();
    super.onInit();
  }

  itemChatClick(BuildContext context) {
    if (petInfo.value.busi == 1) {
      FTips.toast("You can't do this with your own pet");
      return;
    }
    ChatBottomSheet.show(context, petInfo.value.petId!, petInfo.value.userId!,
        petInfo.value.avt!, petInfo.value.name!);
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
    addressGeocoder(friendPetId.value);

    if (SocialStore().followingPetIds.contains(friendPetId.value)) {
      isFollow.value = true;
    }
    FLoading.dismiss();
    update();
  }

  follow() async {
    if (petInfo.value.busi == 1) {
      FTips.toast("You can't do this with your own pet");
      return;
    }

    FLoading.show();
    if (isFollow.value) {
      await FComposer.compose(
          FService.deleteFollow(friendPetId.value),
          FRequestCallback(onSuccess: (d) {
            isFollow.value = false;
            SocialStore().followingPetIds.remove(friendPetId.value);
            update();
          }, parse: (data) {
            return data;
          }));
    } else {
      await FComposer.compose(
          FService.follow(friendPetId.value),
          FRequestCallback(onSuccess: (d) {
            isFollow.value = true;
            SocialStore().followingPetIds.add(friendPetId.value);
            update();
          }, parse: (data) {
            return data;
          }));
    }
    FLoading.dismiss();
  }

  @override
  void onClose() {
    super.onClose();
  }
}
