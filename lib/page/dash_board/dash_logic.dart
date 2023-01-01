import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/data/user_data.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/model/pet_info.dart';
import 'package:followcat/model/user_pet.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:get/get.dart';

class DashBoardLogic extends GetxController {
  CollarInfo item = UserData()
      .collarList
      .firstWhere((element) => element.petId == UserData().defaultPetInfo.petId,
      orElse: () => null);

  setMode(CollarInfo item, int mode) async {
    FLoading.show();
    await FComposer.compose(
        FService.collarMode(item.cid, mode),
        FRequestCallback(onSuccess: (data) async {item.mode = mode;}, parse: (data) {return data;})
    );
    FLoading.dismiss();
  }

  @override
  void onInit() async {
    super.onInit();
  }
}