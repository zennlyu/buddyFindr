import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/model/user_pet.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';

import 'package:get/get.dart';

class FollowLogic extends GetxController {
  var currentType = FollowType.following.obs;

  setType(FollowType type) {
    currentType.value = type;
  }

  var followingList = <UserPet>[].obs;
  var followerList = <UserPet>[].obs;
  List<UserPet> get petList =>
      currentType.value == FollowType.follower ? followerList : followingList;
  @override
  void onInit() async {
    await getFollowList();
    followerList.value = await FComposer.compose<List<UserPet>>(
            FService.followerList(), FRequestCallback(parse: (data) {
          return UserPet.listFromJson(data['list']);
        })) ??
        [];
    super.onInit();
  }

  getFollowList() async {
    followingList.value = await FComposer.compose<List<UserPet>>(
            FService.followList(), FRequestCallback(parse: (data) {
          return UserPet.listFromJson(data['list']);
        })) ??
        [];
  }

  following(friendPetId) async {
    FLoading.show();
    await FComposer.compose(FService.deleteFollow(friendPetId),
        FRequestCallback(parse: (data) {
      return data;
    }));

    await getFollowList();
    FLoading.dismiss();
  }
}

enum FollowType { recommended, follower, following }

