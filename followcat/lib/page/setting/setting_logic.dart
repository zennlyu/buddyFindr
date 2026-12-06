import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:followcat/core/event_bus.dart';
import 'package:followcat/core/subscriptions.dart';
import 'package:followcat/data/app_ui_state.dart';
import 'package:followcat/data/pet_store.dart';

class SettingLogic extends GetxController with SubscriptionTracker {
  @override
  void onClose() {
    cancelAll();
    super.onClose();
  }

  @override
  void onInit() {
    bind(eventBus.on<UpdateDefaultPetEvent>(), (event) async {
      update();
    });
    bind(eventBus.on<UpdateCollarEvent>(), (event) async {
      update();
    });
    bind(eventBus.on<UpdatePetInfoEvent>(), (event) async {
      update();
    });
    bind(eventBus.on<UpdateCollarListEvent>(), (event) async {
      update();
    });
    bind(eventBus.on<UpdateBatteryPercent>(), (event) async {
      update();
    });
    super.onInit();
  }

  setMode(CollarInfo item, int mode) async {
    FLoading.show();
    await FComposer.compose(
        FService.collarMode(item.cid, mode),
        FRequestCallback(onSuccess: (data) async {
          item.mode = mode;
          update();
        }, parse: (data) {
          return data;
        }));
    FLoading.dismiss();
  }

  setReset() async {
    FLoading.show();
    await FComposer.compose(
        FService.reset(PetStore().defaultCollarInfo.cid),
        FRequestCallback(onComplete: (s) {
          if (s) {
            FTips.toast('Reset failed'.tr);
          }
        }, onSuccess: (data) async {
          FTips.toast('reset successfully'.tr);
          update();
        }, parse: (data) {
          return data;
        }));
    FLoading.dismiss();
  }

  setVisible(CollarInfo item, int visible) async {
    try {
      FLoading.show();
      await FComposer.compose(
          FService.collarVisible(item.cid, visible),
          FRequestCallback(onSuccess: (data) async {
            item.visible = visible;
            AppUiState().placeRefresh = true;
            update();
          }, parse: (data) {
            return data;
          }));
      FLoading.dismiss();
    } catch (e) {
      FLoading.dismiss();
    }
  }

  updateBattery(CollarInfo item) async {
    try {
      FLoading.show();
      await FComposer.compose(
          FService.battery(item.cid),
          FRequestCallback(
              onSuccess: (data) async {},
              parse: (data) {
                return data;
              }));
      FLoading.dismiss();
    } catch (e) {
      FLoading.dismiss();
    }
  }
}
