import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:followcat/core/event_bus.dart';
import 'package:followcat/core/subscriptions.dart';
import 'package:followcat/data/pet_store.dart';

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
    name.value = PetStore().defaultPetInfo.name!;
    avt.value = PetStore().defaultPetInfo.avt!;
    bind(eventBus.on<UpdateDefaultPetEvent>(), (event) async {
      name.value = PetStore().defaultPetInfo.name!;
      avt.value = PetStore().defaultPetInfo.avt!;
      update();
    });
    bind(eventBus.on<UpdatePetInfoEvent>(), (event) async {
      name.value = PetStore().defaultPetInfo.name!;
      avt.value = PetStore().defaultPetInfo.avt!;
      update();
    });

    super.onInit();
  }
}
