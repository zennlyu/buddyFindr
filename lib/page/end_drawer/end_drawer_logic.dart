import 'package:followcat/util/event_bus_action.dart';
import 'package:followcat/compat/getx_shim.dart';
import '../../data/user_data.dart';
import 'package:followcat/core/event_bus.dart';

class EndDrawerLogic extends GetxController {
  var avt = "".obs;
  var name = "".obs;
  @override
  void onInit() {
    name.value  = UserData().defaultPetInfo.name!;
    avt.value  = UserData().defaultPetInfo.avt!;
    eventBus.on<UpdateDefaultPetEvent>().listen((event)async{
      name.value  = UserData().defaultPetInfo.name!;
      avt.value  = UserData().defaultPetInfo.avt!;
      update();
    });
    eventBus.on<UpdatePetInfoEvent>().listen((event)async{
      name.value  = UserData().defaultPetInfo.name!;
      avt.value  = UserData().defaultPetInfo.avt!;
      update();
    });

    super.onInit();
  }
}
