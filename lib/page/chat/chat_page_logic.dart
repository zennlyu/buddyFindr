import 'package:followcat/compat/getx_shim.dart';
import '../../model/chat_info.dart';

class ChatPageLogic extends GetxController {
  late String friendPetId;
  late String friendUserId;
  late String friendPetAvt;
  late String friendPetName;
  late Function updateFollow;
  late ChatUser sendUser;

  @override
  void onInit() {
    // TODO: implement onInit
    if (Get.arguments != null) {
      friendPetId = Get.arguments["friendPetId"];
      friendUserId = Get.arguments["friendUserId"];
      friendPetAvt = Get.arguments["friendPetAvt"];
      friendPetName = Get.arguments["friendPetName"];
      updateFollow = Get.arguments["updateFollow"];
      sendUser = Get.arguments["sendUser"];
    }
    super.onInit();
  }
}
