// ============================================================================
// pet_store.dart — the user's pets and their collars
// ============================================================================
// Extracted from the former UserData god object. Pets and collars are kept together because the
// "default pet" and "default collar" selection rules are mutually dependent
// (default pet -> matching collar and vice versa).

import 'dart:convert';

import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/core/event_bus.dart';
import 'package:followcat/data/app_ui_state.dart';
import 'package:followcat/data/session_store.dart';
import 'package:followcat/data/social_store.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/model/pet_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/util/websocket_manager.dart';

class PetStore {
  static final PetStore _instance = PetStore._();
  factory PetStore() => _instance;
  PetStore._();

  static const int catNum = 6;

  List<PetInfo> petInfoList = [];
  List<CollarInfo> collarList = [];
  late PetInfo defaultPetInfo;
  late CollarInfo defaultCollarInfo;

  List<PetInfo> get notCollarPetInfoList => petInfoList
      .where((element) =>
          !(collarList.map((e) => e.petId).toList()).contains(element.petId))
      .toList();

  List<PetInfo> get collarPetInfoList => petInfoList
      .where((element) =>
          (collarList.map((e) => e.petId).toList()).contains(element.petId))
      .toList();

  List<PetInfo> get removeDefaultList =>
      petInfoList.where((e) => e.petId != defaultPetInfo.petId).toList();

  bool isNotCollarPet(Object? petId) =>
      notCollarPetInfoList.map((e) => e.petId).toList().contains(petId);

  /// Load the pet list and re-bind the default pet to the same id.
  Future<void> loadPets() async {
    petInfoList = await FComposer.compose<List<PetInfo>>(
            FService.pets(),
            FRequestCallback(
                parse: (data) => PetInfo.listFromJson(data['list']))) ??
        [];
    defaultPetInfo = petInfoList.firstWhere(
        (element) => element.petId == defaultPetInfo.petId,
        orElse: () => defaultPetInfo);
  }

  /// Load collars, then restore both defaults.
  Future<void> loadCollars() async {
    collarList = await FComposer.compose<List<CollarInfo>>(
            FService.userCollars(),
            FRequestCallback(
                parse: (data) => CollarInfo.listFromJson(data['list']))) ??
        [];
    initDefaultPetInfo();
    AppLog.d('collarList = ${collarList.length}');
  }

  /// Refresh collars after bind/unbind and notify pages.
  Future<void> refreshCollars({CollarInfo? deleteC}) async {
    await loadCollars();
    eventBus.fire(UpdateCollarEvent());
    if (deleteC?.cid == defaultCollarInfo.cid) {
      defaultCollarInfo = CollarInfo();
    }
  }

  /// Restore the stored default pet and its matching collar.
  void initDefaultPetInfo() {
    final defaultCat = StorageManager.sharedPreferences.getString(
            FStorageKey.defaultCat + (SessionStore().userInfo.userid ?? '')) ??
        '';
    defaultPetInfo = PetInfo.fromJson(json.decode(defaultCat));
    defaultCollarInfo = collarList.firstWhere(
        (element) => element.petId == defaultPetInfo.petId,
        orElse: () => CollarInfo());
    StorageManager.sharedPreferences.setString(
        FStorageKey.defaultCat + (SessionStore().userInfo.userid ?? ''),
        json.encode(defaultPetInfo.toJson()));
    AppLog.d('defaultPetInfo  = ${defaultPetInfo.toJson()}');
    SocialStore().refresh(defaultPetInfo.petId);
  }

  /// Switch the default pet (and its collar), persist it and notify pages.
  void setDefaultPetInfo(PetInfo petInfo) {
    WebSocketManager().send({});
    AppLog.d('petId = ${petInfo.petId} collarList = ${collarList.length}');
    defaultCollarInfo = collarList.firstWhere(
        (element) => element.petId == petInfo.petId,
        orElse: () => CollarInfo());
    defaultPetInfo = petInfo;
    StorageManager.sharedPreferences.setString(
        FStorageKey.defaultCat + SessionStore().userInfo.userid!,
        json.encode(petInfo.toJson()));
    eventBus.fire(UpdateDefaultPetEvent());
    AppUiState().needRefresh();
    SocialStore().refresh(petInfo.petId);
  }
}
