import 'package:flutter/foundation.dart';
import 'package:followcat/data/app_controller.dart';

class CatRegisterLogic extends AppController {
  final ValueNotifier<bool> petCatType = ValueNotifier<bool>(true);

  void changPetType() {
    petCatType.value = !petCatType.value;
  }

  @override
  void dispose() {
    petCatType.dispose();
    super.dispose();
  }
}
