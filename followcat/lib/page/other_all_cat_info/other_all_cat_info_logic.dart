import 'package:followcat/model/pet_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/util/nav.dart';

class OtherAllCatInfoLogic extends GetxController {
  var petInfoList = <PetInfo>[].obs;
  var userId = ''.obs;
  @override
  void onInit() async {
    userId.value = Nav.arguments?.toString() ?? '';
    AppLog.d('userId = ${userId.value}');
    petInfoList.value = await FComposer.compose<List<PetInfo>>(
            FService.pets(userId: userId.value),
            FRequestCallback(parse: (data) {
          return PetInfo.listFromJson(data['list']);
        })) ??
        <PetInfo>[];
    update();
    super.onInit();
  }
}
