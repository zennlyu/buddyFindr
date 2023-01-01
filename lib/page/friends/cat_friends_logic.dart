import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

import '../../base_widget/f_tips.dart';
import '../../model/user_pet.dart';
import '../../network/composer/f_composer.dart';
import '../../network/composer/f_request_callback.dart';
import '../../network/service/f_service.dart';

class CatFriendsLogic extends GetxController {
  var currentType = FollowType.following.obs;

  String petId = null;

  setType(FollowType type) {
    currentType.value = type;
  }

  var followingList = <UserPet>[].obs;
  var followerList = <UserPet>[].obs;

  List<UserPet> get petList =>
      currentType.value == FollowType.follower ? followerList : followingList;

  @override
  void onInit() async {
    petId = Get.arguments['catId'];
    await getFollowList();
    await getFollowerList();
    addAllAddress();
    super.onInit();
  }

  getFollowList() async {
    followingList.value = await FComposer.compose<List<UserPet>>(
            FService.followList(petId: petId), FRequestCallback(parse: (data) {
          return UserPet.listFromJson(data['list']);
        })) ??
        [];
  }

  getFollowerList() async {
    followerList.value = await FComposer.compose<List<UserPet>>(
            FService.followerList(petId: petId), FRequestCallback(parse: (data) {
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

  Future<String> addressGeocoder(String lo, String la) async {
    List<Placemark> placemarks = await placemarkFromCoordinates(
        double.parse(la), double.parse(lo),
        localeIdentifier: "en");

    if (placemarks.isEmpty) return "";
    return '${placemarks.first.name}, ${placemarks.first.administrativeArea}';
  }


  addAllAddress() {
    followingList.map((element) async {
      element.address = await addressGeocoder(element.lo,element.la);
     }
    );

    followerList.map((element) async {
      element.address = await addressGeocoder(element.lo,element.la);
    }
    );
  }


}

enum FollowType { recommended, follower, following }
