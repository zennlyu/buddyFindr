import 'package:followcat/model/pet_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/event_bus_action.dart';
import 'package:get/get.dart';

import '../../main.dart';

class OtherAllCatInfoLogic extends GetxController {
  var petInfoList = <PetInfo>[].obs;
  var userId = ''.obs;
  @override
  void onInit() async {
    userId.value = Get.arguments;
    print('userId = ${userId.value}');
    petInfoList.value = await FComposer.compose<List<PetInfo>>(
        FService.pets(userId: userId.value), FRequestCallback(parse: (data) {
      return PetInfo.listFromJson(data['list']);
    }));
    update();
    super.onInit();
  }
}
