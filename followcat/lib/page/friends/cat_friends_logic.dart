import 'package:geocoding/geocoding.dart';
import 'package:flutter/foundation.dart';
import 'package:followcat/data/app_controller.dart';
import 'package:followcat/util/nav.dart';

import '../../base_widget/f_tips.dart';
import '../../model/user_pet.dart';
import '../../network/composer/f_composer.dart';
import '../../network/composer/f_request_callback.dart';
import '../../network/service/f_service.dart';

class CatFriendsLogic extends AppController {
  final ValueNotifier<FollowType> currentType =
      ValueNotifier<FollowType>(FollowType.following);

  late String petId;

  setType(FollowType type) {
    currentType.value = type;
  }

  final ValueNotifier<List<UserPet>> followingList =
      ValueNotifier<List<UserPet>>(<UserPet>[]);
  final ValueNotifier<List<UserPet>> followerList =
      ValueNotifier<List<UserPet>>(<UserPet>[]);

  List<UserPet> get petList => currentType.value == FollowType.follower
      ? followerList.value
      : followingList.value;

  @override
  void dispose() {
    currentType.dispose();
    followingList.dispose();
    followerList.dispose();
    super.dispose();
  }

  @override
  void onInit() async {
    final args = Nav.arguments;
    petId = args is Map ? (args['catId'] ?? '') : '';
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
            FService.followerList(petId: petId),
            FRequestCallback(parse: (data) {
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
    followingList.value.map((element) async {
      element.address = await addressGeocoder(element.lo!, element.la!);
    });

    followerList.value.map((element) async {
      element.address = await addressGeocoder(element.lo!, element.la!);
    });
  }
}

enum FollowType { recommended, follower, following }
