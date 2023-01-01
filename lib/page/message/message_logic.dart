import 'package:followcat/data/base_data.dart';
import 'package:followcat/model/official_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:get/get.dart';

import '../../data/user_data.dart';
import '../../main.dart';
import '../../model/chat_info.dart';
import '../../model/collar_info.dart';
import '../../util/websocket_manager.dart';

class MessageLogic extends GetxController {
  var currentType = MessageType.official.obs;
  var oList = <OfficialInfo>[].obs;
  var chatList = <ChatInfo>[].obs;
  var page = 1.obs;

  var percent = 0;

  Future getBatteryPercentage(CollarInfo item) async {
    if(item == null)return;
    percent = await FComposer.compose(
        FService.particularCollar(item.cid),
        FRequestCallback(
          parse: (data) {
            // print("电池的电量是: " + data['battery'].toString());
            return data['battery'];
          },
        )
    );
  }

  @override
  void onInit() {
    eventBus.on<UpdateDefaultPetEvent>().listen((event) async {
      update();
    });
    eventBus.on<UpdatePetInfoEvent>().listen((event) async {
      update();
    });
    eventBus.on<UpdateBatteryPercent>().listen((event) async {
      percent = event.battery;
      update();
    });
    super.onInit();

    getBatteryPercentage(UserData().defaultCollarInfo);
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
    if (BaseData().haveCatChat) {
      BaseData().setHaveCatChat(false);
    }
    if (type == currentType.value) return;
    currentType.value = type;
    if (type == MessageType.official) getOfficalList();
  }
}

enum MessageType { official, cats }

