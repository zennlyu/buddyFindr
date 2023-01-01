import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/data/base_data.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:get/get.dart';

import '../../main.dart';

class SettingLogic extends GetxController {
  @override
  void onInit() {
    eventBus.on<UpdateDefaultPetEvent>().listen((event) async {
      update();
    });
    eventBus.on<UpdateCollarEvent>().listen((event) async {
      update();
    });
    eventBus.on<UpdatePetInfoEvent>().listen((event) async {
      update();
    });
    eventBus.on<UpdateCollarListEvent>().listen((event) async {
      update();
    });
    eventBus.on<UpdateBatteryPercent>().listen((event) async {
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
        FService.reset(UserData().defaultCollarInfo?.cid),
        FRequestCallback(onComplete: (s) {
          if (!s) {
            FTips.toast('复位接口调用失败');
          }
        }, onSuccess: (data) async {
          FTips.toast('复位接口调用成功');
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
            BaseData().placeRefresh = true;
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
