import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/data/app_controller.dart';
import 'package:followcat/core/event_bus.dart';
import 'package:followcat/core/subscriptions.dart';
import 'package:followcat/data/pet_store.dart';

class EndDrawerLogic extends AppController with SubscriptionTracker {
  @override
  void onClose() {
    cancelAll();
    super.onClose();
  }

  String avt = "";
  String name = "";
  @override
  void onInit() {
    name = PetStore().defaultPetInfo.name!;
    avt = PetStore().defaultPetInfo.avt!;
    bind(eventBus.on<UpdateDefaultPetEvent>(), (event) async {
      name = PetStore().defaultPetInfo.name!;
      avt = PetStore().defaultPetInfo.avt!;
      update();
    });
    bind(eventBus.on<UpdatePetInfoEvent>(), (event) async {
      name = PetStore().defaultPetInfo.name!;
      avt = PetStore().defaultPetInfo.avt!;
      update();
    });

    super.onInit();
  }
}
