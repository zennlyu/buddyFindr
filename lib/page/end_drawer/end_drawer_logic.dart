import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/compat/getx_shim.dart';
import '../../data/user_data.dart';
import 'package:followcat/core/event_bus.dart';
import 'package:followcat/core/subscriptions.dart';

class EndDrawerLogic extends GetxController with SubscriptionTracker {
  @override
  void onClose() {
    cancelAll();
    super.onClose();
  }

  var avt = "".obs;
  var name = "".obs;
  @override
  void onInit() {
    name.value = UserData().defaultPetInfo.name!;
    avt.value = UserData().defaultPetInfo.avt!;
    bind(eventBus.on<UpdateDefaultPetEvent>(), (event) async {
      name.value = UserData().defaultPetInfo.name!;
      avt.value = UserData().defaultPetInfo.avt!;
      update();
    });
    bind(eventBus.on<UpdatePetInfoEvent>(), (event) async {
      name.value = UserData().defaultPetInfo.name!;
      avt.value = UserData().defaultPetInfo.avt!;
      update();
    });

    super.onInit();
  }
}
