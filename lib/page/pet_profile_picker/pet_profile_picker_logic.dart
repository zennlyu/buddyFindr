import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

import '../../base_widget/f_tips.dart';
import '../../data/user_data.dart';
import '../../network/composer/f_composer.dart';
import '../../network/composer/f_request_callback.dart';
import '../../network/service/f_service.dart';

class PetProfilePickerLogic extends GetxController {
  String petId;
  var images = [].obs;
  int family;
  var iconIndex = 1.obs;
  var imagesUrl = "".obs;

  List<String> get imgArray {
    return family == 1
        ? [
            'assets/icons_v2.1/cat_mask_1.svg',
            'assets/icons_v2.1/cat_mask_2.svg',
            'assets/icons_v2.1/cat_mask_3.svg',
            'assets/icons_v2.1/cat_mask_4.svg',
            'assets/icons_v2.1/cat_mask_5.svg',
          ]
        : [
            'assets/icons_v2.1/dog_mask_1.svg',
            'assets/icons_v2.1/dog_mask_2.svg',
            'assets/icons_v2.1/dog_mask_3.svg',
            'assets/icons_v2.1/dog_mask_4.svg',
            'assets/icons_v2.1/dog_mask_5.svg',
          ];
  }

  getPetAvatars(shape) async {
    iconIndex.value = shape;
    List imgs = await FComposer.compose(
        FService.getPetAvatars(family, shape),
        FRequestCallback(
            onSuccess: (data) async {},
            parse: (data) {
              return data["list"];
            }));
    int j = 0;
    int k = 0;
    if (imgs.length == 32) {
      j = 4;
      k = 8;
    }
    if (imgs.length == 24) {
      j = 4;
      k = 6;
    }
    if (imgs.length == 18) {
      j = 3;
      k = 6;
    }

    if (j != 0) {
      List temp = [];
      for (var i = 0; i < imgs.length; i++) {
        var index = i % j * k + i ~/ j;
        temp.add(imgs[index]);
      }
      images.value = temp;
    } else {
      images.value = imgs;
    }

    if (imagesUrl.value.isEmpty) {
      imagesUrl.value = images.first;
    }

    FLoading.dismiss();
  }

  @override
  void onInit() {
    family = Get.arguments['family'];
    getPetAvatars(1);
    super.onInit();
  }
}
