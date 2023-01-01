import 'package:get/get.dart';
import '../../model/chat_info.dart';

class ChatPageLogic extends GetxController {
  String friendPetId;
  String friendUserId;
  String friendPetAvt;
  String friendPetName;
  Function updateFollow;
  ChatUser sendUser;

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
