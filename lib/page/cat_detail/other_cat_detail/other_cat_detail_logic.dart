import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/model/pet_info.dart';
import 'package:followcat/model/user_pet.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:get/get.dart';

class OtherCatDetailLogic extends GetxController {
  var petInfo = PetInfo().obs;
  var petList = <UserPet>[].obs;
  var isFollow = false.obs;
  var friendPetId = ''.obs;
  var userId = ''.obs;

  @override
  void onInit() async {

    super.onInit();
  }

  initData() async {
    FLoading.show();
    friendPetId.value = Get.arguments['petId'];
    userId.value = Get.arguments['userId'];
    petInfo.value =
        await FComposer.compose<PetInfo>(FService.petInfo(friendPetId.value),
                FRequestCallback(parse: (data) {
              return PetInfo.fromJson(data);
            })) ??
            PetInfo();
    petList.value = await FComposer.compose<List<UserPet>>(
            FService.followList(), FRequestCallback(parse: (data) {
          return UserPet.listFromJson(data['list']);
        })) ??
        [];

    if (petList
        .map((element) => element.petId)
        .toList()
        .contains(friendPetId.value)) {

      isFollow.value = true;
    }
    FLoading.dismiss();
    update();
  }

  updateFollow(v) {

    isFollow.value = v;
    update();
  }

  follow() async {
    FLoading.show();
    if (isFollow.value) {
      await FComposer.compose(
          FService.deleteFollow(friendPetId.value),
          FRequestCallback(onSuccess: (d) {
            isFollow.value = false;
            update();
          }, parse: (data) {
            return data;
          }));
    } else {
      await FComposer.compose(
          FService.follow(friendPetId.value),
          FRequestCallback(onSuccess: (d) {
            isFollow.value = true;
            update();
          }, parse: (data) {
            return data;
          }));
    }
    FLoading.dismiss();
  }
}

