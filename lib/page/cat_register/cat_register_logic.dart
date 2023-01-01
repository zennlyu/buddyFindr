import 'package:get/get.dart';

class CatRegisterLogic extends GetxController {
  var petCatType = true.obs;

  changPetType(){
    petCatType.value = !petCatType.value;
  }

  @override
  void dispose() {
    super.dispose();
  }

}
