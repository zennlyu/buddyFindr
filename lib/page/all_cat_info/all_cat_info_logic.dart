import 'package:followcat/util/event_bus_action.dart';

import 'package:followcat/compat/getx_shim.dart';
import 'package:followcat/core/event_bus.dart';
import 'package:followcat/core/subscriptions.dart';

class AllCatInfoLogic extends GetxController with SubscriptionTracker {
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
    bind(eventBus.on<UpdatePetInfoEvent>(), (event) async {
      update();
    });

    super.onInit();
  }
}
