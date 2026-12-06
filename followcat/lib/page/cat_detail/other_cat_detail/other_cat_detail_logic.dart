import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/model/pet_info.dart';
import 'package:followcat/model/user_pet.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:flutter/foundation.dart';
import 'package:followcat/data/app_controller.dart';
import 'package:followcat/util/nav.dart';

class OtherCatDetailLogic extends AppController {
  final ValueNotifier<PetInfo> petInfo = ValueNotifier<PetInfo>(PetInfo());
  List<UserPet> petList = <UserPet>[];
  final ValueNotifier<bool> isFollow = ValueNotifier<bool>(false);
  final ValueNotifier<String> friendPetId = ValueNotifier<String>('');
  final ValueNotifier<String> userId = ValueNotifier<String>('');

  initData() async {
    FLoading.show();
    final args = Nav.arguments;
    friendPetId.value = args is Map ? (args['petId'] ?? '') : '';
    userId.value = args is Map ? (args['userId'] ?? '') : '';
    petInfo.value =
        await FComposer.compose<PetInfo>(FService.petInfo(friendPetId.value),
                FRequestCallback(parse: (data) {
              return PetInfo.fromJson(data);
            })) ??
            PetInfo();
    petList = await FComposer.compose<List<UserPet>>(FService.followList(),
            FRequestCallback(parse: (data) {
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
