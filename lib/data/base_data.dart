//基础数据 使用方式 BaseData().
import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/model/breed_info.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/core/event_bus.dart';
import 'package:followcat/core/app_log.dart';

class BaseData {
  static final BaseData _instance = BaseData._();
  late BreedInfo breedInfo;
  int homeTabIndex = 3;

  bool placeRefresh = false;
  bool findRefresh = false;
  bool haveCatChat = false;
  setHaveCatChat(bool b) {
    haveCatChat = b;
    StorageManager.sharedPreferences.setBool(FStorageKey.haveCatChat, b);
    eventBus.fire(NewMessageEvent());
  }

  getHaveCatChat() {
    haveCatChat =
        StorageManager.sharedPreferences.getBool(FStorageKey.haveCatChat) ??
            false;
    return haveCatChat;
  }

  // List<AnimalType> animalTypeList() {
  //   List<AnimalType> cat =
  //   breedInfo.cat.map((e) => AnimalType(name: e, grade: 2)).toList();
  //   List<AnimalType> dog =
  //   breedInfo.dog.map((e) => AnimalType(name: e, grade: 2)).toList();
  //
  //   return [
  //     /*AnimalType(name: 'Cat', grade:1,child: [
  //     AnimalType(name: 'Breeds',grade:2, child: [
  //       AnimalType(name: 'Abyssinian',grade:3),
  //       AnimalType(name: 'American Bobtail',grade:3),
  //       AnimalType(name: 'American Curl',grade:3),
  //       AnimalType(name: 'American Shorthair',grade:3),
  //       AnimalType(name: 'American WIrehair',grade:3),
  //       AnimalType(name: 'Blinese',grade:3),
  //       AnimalType(name: 'Bengal',grade:3),
  //       AnimalType(name: 'Birman',grade:3),
  //       AnimalType(name: 'British Shorthair',grade:3),
  //       AnimalType(name: 'Burmese',grade:3),
  //     ]),
  //     AnimalType(name: 'Gender',grade:2, child: [
  //       AnimalType(name: 'Male',grade:3),
  //       AnimalType(name: 'Female',grade:3),
  //       AnimalType(name: 'Male/ sterilized',grade:3),
  //       AnimalType(name: 'Femail / sterilized',grade:3),
  //     ]),
  //     AnimalType(name: 'Age',grade:2, child: [
  //       AnimalType(name: '< 1',grade:3),
  //       AnimalType(name: '1',grade:3),
  //       AnimalType(name: '2',grade:3),
  //       AnimalType(name: '...',grade:3),
  //       AnimalType(name: '20',grade:3),
  //       AnimalType(name: '>20',grade:3),
  //     ])
  //   ]),*/
  //     AnimalType(name: 'Track', grade: 1, child: [
  //       AnimalType(name: 'Last Day', grade: 2),
  //       AnimalType(name: 'Last Week', grade: 2),
  //       AnimalType(name: 'Last Month', grade: 2),
  //     ]),
  //     // AnimalType(name: 'Territory',grade:1),
  //     AnimalType(
  //         name: 'Breeds',
  //         grade: 1,
  //         child: UserData().defaultPetInfo?.isDog ?? false ? dog : cat),
  //     AnimalType(name: 'CFA', grade: 1, child: [
  //       AnimalType(name: 'CFA Cattery', grade: 2),
  //       AnimalType(name: 'CFA Show', grade: 2),
  //     ]),
  //     AnimalType(name: 'ID', grade: 1),
  //
  //     // AnimalType(name: 'Post',grade:1),
  //   ];
  // }

  needRefresh() {
    if (homeTabIndex == 3) {
      placeRefresh = true;
      eventBus.fire(RefreshTabEvent(tab: 3));
    }
    placeRefresh = true;
    findRefresh = true;
  }

  placeHaveRefresh() {
    placeRefresh = false;
  }

  findHaveRefresh() {
    findRefresh = false;
  }

  setHomeTabIndex(int v) {
    homeTabIndex = v;
    AppLog.d('setHomeTabIndex = $v');
    eventBus.fire(RefreshTabEvent(tab: v));
  }

  int getPetBreedId(bool isDog, String petName) {
    List<PetIdInfo> petList = isDog
        ? (BaseData().breedInfo.dogModels ?? <PetIdInfo>[])
        : (BaseData().breedInfo.catModels ?? <PetIdInfo>[]);
    PetIdInfo info = petList.firstWhere((element) => element.breed == petName);
    return info.id!;
  }

  factory BaseData() {
    return _instance;
  }

  BaseData._() : super();
}
