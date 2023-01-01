import 'package:followcat/data/user_data.dart';

class ChatInfo {
  String mid;
  ChatUser sender;
  ChatUser recipient;
  String msgType;
  Msg msg;
  int ts;
  String latestMsg;
  bool unreadFlag;
  bool get isMy {
    if ('${sender.userid}' == UserData().userToken.userid) {
      return true;
    }
    return false;
  }

  ChatInfo({this.mid, this.sender, this.msgType, this.msg, this.ts, this.recipient});

  ChatInfo.fromJson(Map<String, dynamic> json) {
    mid = json['mid'];
    sender = ChatUser.fromJson(json['sender']);
    recipient = ChatUser.fromJson(json['recipient']);
    latestMsg = json['latest_msg'];
    unreadFlag = json['unread_flag'];
    msgType = json['msg_type'];
    msg = json['msg'] != null ? new Msg.fromJson(json['msg']) : null;
    ts = json['ts'];
  }
  static List<ChatInfo> listFromJson(List jsonList) {
    return (jsonList?.length ?? 0) == 0
        ? []
        : jsonList.map((e) => ChatInfo.fromJson(e)).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['mid'] = this.mid;
    data['sender'] = this.sender;
    data['recipient'] = this.recipient;
    data['latest_msg'] = this.latestMsg;
    data['msg_type'] = this.msgType;
    if (this.msg != null) {
      data['msg'] = this.msg.toJson();
    }
    data['ts'] = this.ts;
    return data;
  }
}

class Msg {
  String text;

  Msg({this.text});

  Msg.fromJson(Map<String, dynamic> json) {
    text = json['text'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['text'] = this.text;
    return data;
  }
}

class ChatUser {
  dynamic userid;
  dynamic petId;
  String name;
  String avt;

  ChatUser({this.userid, this.petId, this.name, this.avt});

  ChatUser.fromJson(Map<String, dynamic> json) {
    userid = json['userid'];
    petId = json['pet_id'];
    name = json['name'];
    avt = json['avt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['userid'] = this.userid;
    data['pet_id'] = this.petId;
    data['name'] = this.name;
    data['avt'] = this.avt;
    return data;
  }
}
