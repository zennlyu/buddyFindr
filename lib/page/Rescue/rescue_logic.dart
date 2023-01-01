import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../../base_widget/f_tips.dart';
import '../../data/user_data.dart';
import '../../main.dart';
import '../../model/lost_pet_gps_info.dart';
import '../../model/user_pet.dart';
import '../../network/composer/f_composer.dart';
import '../../network/composer/f_request_callback.dart';
import '../../network/service/f_service.dart';
import '../../util/event_bus_action.dart';
import '../../util/f_util.dart';

class RescueLogic extends GetxController {
  var currentType = RescueType.Mine.obs;

  setType(RescueType type) {
    currentType.value = type;
    update();
  }

  var mineList = <LostPetGpsInfo>[].obs;
  var saveList = <LostPetGpsInfo>[].obs;
  List get petList =>
      currentType.value == RescueType.Mine ? mineList : saveList;

  @override
  void onInit() async {
    await getMineList();
    await getSaveList();
    eventBus.on<UploadLostListMapPetEvent>().listen((event) async {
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
    if (UserData().currentPosition == null) {
      FTips.toast("Failed to obtain the latitude and longitude");
      return;
    }
    return FUtil.getDistanceUnit(
        la,
        lo,
        UserData().currentPosition.latitude,
        UserData().currentPosition.longitude);
  }

  changeItemStatus(String petId, int status) async {
    await FComposer.compose(
        FService.changeLostPetStatus(petId, status),
        FRequestCallback(onSuccess: (data) async {
          // var peGpsInfo = mineList.firstWhere((element) =>  element.petId == petId);
          // peGpsInfo.is_lost = status == 0? 1:0;
          getMineList();
          eventBus.fire(UploadLostListMapPetEvent());
          print("2222222222222222222");
          print(data);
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
          print(data);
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
          UserData().collectionLostPetInfo.remove(petId);
        }, parse: (data) {
          return data;
        }));
  }
}

enum RescueType { Mine, Saved }
