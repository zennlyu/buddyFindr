import 'package:followcat/compat/getx_shim.dart';

class CatRegisterLogic extends GetxController {
  var petCatType = true.obs;

  changPetType() {
    petCatType.value = !petCatType.value;
  }

  @override
  void dispose() {
    super.dispose();
  }
}
