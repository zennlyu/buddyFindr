import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/model/collar_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:followcat/data/pet_store.dart';

class DashBoardLogic extends GetxController {
  CollarInfo item = PetStore().collarList.firstWhere(
      (element) => element.petId == PetStore().defaultPetInfo.petId,
      orElse: () => CollarInfo());

  setMode(CollarInfo item, int mode) async {
    FLoading.show();
    await FComposer.compose(
        FService.collarMode(item.cid, mode),
        FRequestCallback(onSuccess: (data) async {
          item.mode = mode;
        }, parse: (data) {
          return data;
        }));
    FLoading.dismiss();
  }

  @override
  void onInit() async {
    super.onInit();
  }
}
