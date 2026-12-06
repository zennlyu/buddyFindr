// ============================================================================
// social_store.dart — follow/saved-lost pet id sets for the current pet
// ============================================================================
// Extracted from the former UserData god object. Owns the two id lists that drive follow buttons and
// saved-lost markers; refreshing them is fire-and-forget, matching the old
// behaviour.

import 'package:followcat/model/Lost_pet_gps_info.dart';
import 'package:followcat/model/user_pet.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';

class SocialStore {
  static final SocialStore _instance = SocialStore._();
  factory SocialStore() => _instance;
  SocialStore._();

  List<String> followingPetIds = [];
  List<String> savedLostPetIds = [];

  /// Refresh both id sets for [petId] (fire-and-forget, like the old code).
  void refresh(String? petId) {
    _loadFollowing(petId);
    _loadSavedLostPets();
  }

  Future<void> _loadFollowing(String? petId) async {
    final list = await FComposer.compose<List<UserPet>>(
            FService.followList(petId: petId),
            FRequestCallback(
                parse: (data) => UserPet.listFromJson(data['list']))) ??
        [];
    followingPetIds = list.map((e) => e.petId ?? '').toList();
  }

  Future<void> _loadSavedLostPets() async {
    final list = await FComposer.compose<List<LostPetGpsInfo>>(
            FService.getLostCollection(),
            FRequestCallback(
                parse: (data) => LostPetGpsInfo.listFromJson(data['list']))) ??
        [];
    savedLostPetIds = list.map((e) => e.petId ?? '').toList();
  }
}
