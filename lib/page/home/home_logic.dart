import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/data/base_data.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../main.dart';

class HomeLogic extends GetxController {
  var tabIndex = 0.obs;
  int oldMode;
  Map<MarkerId, Marker> markers = <MarkerId, Marker>{}.obs;

  changeTabIndex(v) {
    if(v == 0 && UserData().defaultCollarInfo == null){
      uploadPetLocation();
    }
    if (v == tabIndex.value) return;
    if (tabIndex.value == 0 && v != 0) {
      oldMode = StorageManager.sharedPreferences.getInt(FStorageKey.oldMode);
      print('oldMode = $oldMode');
      if (oldMode != null) {
        setMode();
      }
    }
    tabIndex.value = v;

    BaseData().setHomeTabIndex(v);
  }

  uploadPetLocation() async {
    await UserData().getCurrentPosition();

    if (UserData().currentPosition == null) {
      return ;
    }
    await FComposer.compose(
        FService.uploadPetNoCollarLocation(UserData().defaultPetInfo.petId,  UserData().currentPosition.longitude , UserData().currentPosition.latitude),
        FRequestCallback(onSuccess: (data) async {
        }, parse: (data) {
          return data;
        }));
  }

  setMode() async {
    FLoading.show();
    await FComposer.compose(
        FService.collarMode(UserData().defaultCollarInfo.cid, oldMode),
        FRequestCallback(onSuccess: (data) async {
          StorageManager.sharedPreferences.remove(FStorageKey.oldMode);
          UserData().defaultCollarInfo.mode = oldMode;
          eventBus.fire(UpdateCollarListEvent());
        }, parse: (data) {
          return data;
        }));
    FLoading.dismiss();
  }
}
