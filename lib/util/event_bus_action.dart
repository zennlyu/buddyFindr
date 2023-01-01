import 'package:followcat/model/chat_info.dart';


class LoginSuccessEvent {
  LoginSuccessEvent();
}

class UpdateDefaultPetEvent {
  UpdateDefaultPetEvent();
}

class UpdateCollarEvent {
  UpdateCollarEvent();
}

//发消息结果监听
class SentMsgResultEvent {
  bool result;
  Map data;
  SentMsgResultEvent({this.result, this.data});
}

//服务端回传消息监听
class GetMsgEvent {
  List<ChatInfo> chatList;
  GetMsgEvent({this.chatList});
}

class NewMessageEvent {
  NewMessageEvent();
}

class GetChatListEvent {

  List<ChatInfo> chatList;
  GetChatListEvent({this.chatList});
}

class RefreshTabEvent {
  int tab;
  RefreshTabEvent({this.tab});
}

class UpdateMapPetInfoEvent {
  UpdateMapPetInfoEvent();
}

class UpdatePetInfoEvent {
  UpdatePetInfoEvent();
}

class UpdateCollarListEvent {
  UpdateCollarListEvent();
}

class SwitchPetChatEvent {
  SwitchPetChatEvent();
}

class UploadLostMapPetEvent {
  UploadLostMapPetEvent();
}
class UploadLostListMapPetEvent {
  UploadLostListMapPetEvent();
}

class UpdateBatteryPercent {
  int battery;
  bool hasCollar;
  UpdateBatteryPercent(this.battery, this.hasCollar);
}

class UpdateAlbumPics {
  UpdateAlbumPics();
}

class UpdateFrequencyEvent {
  UpdateFrequencyEvent();
}