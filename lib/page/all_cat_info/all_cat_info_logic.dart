import 'package:followcat/util/event_bus_action.dart';

import 'package:get/get.dart';

import '../../main.dart';

class AllCatInfoLogic extends GetxController {
  @override
  void onInit() {
    eventBus.on<UpdateDefaultPetEvent>().listen((event) async {
      update();
    });
    eventBus.on<UpdatePetInfoEvent>().listen((event) async {

      update();
    });

    super.onInit();
  }
}
