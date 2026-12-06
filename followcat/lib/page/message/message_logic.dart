import 'package:followcat/model/official_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:flutter/foundation.dart';
import 'package:followcat/data/app_controller.dart';

import 'package:followcat/core/event_bus.dart';
import '../../model/chat_info.dart';
import '../../model/collar_info.dart';
import 'package:followcat/core/subscriptions.dart';
import 'package:followcat/data/app_ui_state.dart';
import 'package:followcat/data/pet_store.dart';

class MessageLogic extends AppController with SubscriptionTracker {
  @override
  void dispose() {
    currentType.dispose();
    oList.dispose();
    chatList.dispose();
    page.dispose();
    super.dispose();
  }

  @override
  void onClose() {
    cancelAll();
    super.onClose();
  }

  final ValueNotifier<MessageType> currentType =
      ValueNotifier<MessageType>(MessageType.official);
  final ValueNotifier<List<OfficialInfo>> oList =
      ValueNotifier<List<OfficialInfo>>(<OfficialInfo>[]);
  final ValueNotifier<List<ChatInfo>> chatList =
      ValueNotifier<List<ChatInfo>>(<ChatInfo>[]);
  final ValueNotifier<int> page = ValueNotifier<int>(1);

  var percent = 0;

  Future getBatteryPercentage(CollarInfo item) async {
    percent = await FComposer.compose(FService.particularCollar(item.cid),
        FRequestCallback(
      parse: (data) {
        // AppLog.d("电池的电量是: " + data['battery'].toString());
        return data['battery'];
      },
    ));
  }

  @override
  void onInit() {
    bind(eventBus.on<UpdateDefaultPetEvent>(), (event) async {
      update();
    });
    bind(eventBus.on<UpdatePetInfoEvent>(), (event) async {
      update();
    });
    bind(eventBus.on<UpdateBatteryPercent>(), (event) async {
      percent = event.battery;
      update();
    });
    super.onInit();

    getBatteryPercentage(PetStore().defaultCollarInfo);
  }

  getOfficalList() async {
    oList.value = await FComposer.compose(
            FService.officalList(),
            FRequestCallback(
                parse: (data) => OfficialInfo.listFromJson(data['list']))) ??
        [];

    OfficialInfo item = OfficialInfo();
    // info.
    item.imageUrl =
        'https://image.ynet.cn/2022/09/11/5c4698895dc5c03ea2a58f7ab552e1c1_620x-_80.jpg';
    item.title = '123231';
    item.body = '123231';
    item.ts = '1661412453253';

    oList.value = [item];
    update();
  }

  setType(MessageType type) {
    if (AppUiState().haveCatChat) {
      AppUiState().setHaveCatChat(false);
    }
    if (type == currentType.value) return;
    currentType.value = type;
    if (type == MessageType.official) getOfficalList();
  }
}

enum MessageType { official, cats }
