import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/common/storage_manager.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:followcat/core/event_bus.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/data/app_ui_state.dart';
import 'package:followcat/data/location_service.dart';

class HomeLogic extends GetxController {
  var tabIndex = 0.obs;
  late int oldMode;
  Map<MarkerId, Marker> markers = <MarkerId, Marker>{}.obs;

  changeTabIndex(v) {
    if (v == 0 && UserData().defaultCollarInfo == null) {
      uploadPetLocation();
    }
    if (v == tabIndex.value) return;
    if (tabIndex.value == 0 && v != 0) {
      oldMode = StorageManager.sharedPreferences.getInt(FStorageKey.oldMode)!;
      AppLog.d('oldMode = $oldMode');
      setMode();
    }
    tabIndex.value = v;

    AppUiState().setHomeTabIndex(v);
  }

  uploadPetLocation() async {
    await LocationService().getCurrentPosition();
    await FComposer.compose(
        FService.uploadPetNoCollarLocation(
            UserData().defaultPetInfo.petId,
            LocationService().currentPosition.longitude,
            LocationService().currentPosition.latitude),
        FRequestCallback(
            onSuccess: (data) async {},
            parse: (data) {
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
