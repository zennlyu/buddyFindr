import 'package:flutter/foundation.dart';
import 'package:followcat/data/app_controller.dart';
import 'package:followcat/util/nav.dart';

import '../../base_widget/f_tips.dart';
import '../../network/composer/f_composer.dart';
import '../../network/composer/f_request_callback.dart';
import '../../network/service/f_service.dart';

class PetProfilePickerLogic extends AppController {
  late String petId;
  final ValueNotifier<List<dynamic>> images =
      ValueNotifier<List<dynamic>>(<dynamic>[]);
  late int family;
  final ValueNotifier<int> iconIndex = ValueNotifier<int>(1);
  final ValueNotifier<String> imagesUrl = ValueNotifier<String>('');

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
      imagesUrl.value = images.value.first;
    }

    FLoading.dismiss();
  }

  @override
  void dispose() {
    images.dispose();
    iconIndex.dispose();
    imagesUrl.dispose();
    super.dispose();
  }

  @override
  void onInit() {
    final args = Nav.arguments;
    family = args is Map ? (args['family'] as int? ?? 0) : 0;
    getPetAvatars(1);
    super.onInit();
  }
}
