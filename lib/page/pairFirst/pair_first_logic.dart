import 'package:followcat/base_widget/f_tips.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:followcat/util/f_route.dart';
import 'package:followcat/compat/getx_shim.dart';
import 'package:followcat/data/session_store.dart';
import 'package:followcat/data/pet_store.dart';

class PairFirstLogic extends GetxController {
  late String petId;

  bindCollar(cid) async {
    await FComposer.compose(
        FService.collar({
          'cid': cid,
          'pet_id': petId,
          "userid": SessionStore().userToken.userid
        }),
        FRequestCallback(onSuccess: (data) async {
          FTips.toast('blufi_success'.tr);
          await PetStore().refreshCollars();
          Map<String, dynamic> p = Get.arguments;
          p['cid'] = cid;
          FRoute.push(FRoute.pairWifi, arguments: p);
        }, parse: (data) {
          return data;
        }));
    FLoading.dismiss();
  }

  @override
  void onInit() {
    petId = Get.arguments['petId'];
    super.onInit();
  }
}
