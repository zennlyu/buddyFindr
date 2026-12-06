import 'package:followcat/model/pet_info.dart';
import 'package:followcat/network/composer/f_composer.dart';
import 'package:followcat/network/composer/f_request_callback.dart';
import 'package:followcat/network/service/f_service.dart';
import 'package:flutter/foundation.dart';
import 'package:followcat/data/app_controller.dart';
import 'package:followcat/core/app_log.dart';
import 'package:followcat/util/nav.dart';

class OtherAllCatInfoLogic extends AppController {
  final ValueNotifier<List<PetInfo>> petInfoList =
      ValueNotifier<List<PetInfo>>(<PetInfo>[]);
  final ValueNotifier<String> userId = ValueNotifier<String>('');
  @override
  void dispose() {
    petInfoList.dispose();
    userId.dispose();
    super.dispose();
  }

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
