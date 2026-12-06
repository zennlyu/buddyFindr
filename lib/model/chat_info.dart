class ChatInfo {
  String? mid;
  ChatUser? sender;
  ChatUser? recipient;
  String? msgType;
  Msg? msg;
  int? ts;
  String? latestMsg;
  bool? unreadFlag;

  /// Whether the sender is [myUserId]. The caller supplies its identity so the
  /// model stays free of global state.
  bool isMine(String? myUserId) => '${sender?.userid}' == myUserId;

  ChatInfo(
      {this.mid, this.sender, this.msgType, this.msg, this.ts, this.recipient});

  ChatInfo.fromJson(Map<String, dynamic> json) {
    mid = json['mid'];
    sender = ChatUser.fromJson(json['sender']);
    recipient = ChatUser.fromJson(json['recipient']);
    latestMsg = json['latest_msg'];
    unreadFlag = json['unread_flag'];
    msgType = json['msg_type'];
    msg = json['msg'] != null ? Msg.fromJson(json['msg']) : null;
    ts = json['ts'];
  }
  static List<ChatInfo> listFromJson(List jsonList) {
    return (jsonList.length) == 0
        ? []
        : jsonList.map((e) => ChatInfo.fromJson(e)).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['mid'] = mid;
    data['sender'] = sender;
    data['recipient'] = recipient;
    data['latest_msg'] = latestMsg;
    data['msg_type'] = msgType;
    if (msg != null) {
      data['msg'] = msg?.toJson();
    }
    data['ts'] = ts;
    return data;
  }
}

class Msg {
  String? text;

  Msg({this.text});

  Msg.fromJson(Map<String, dynamic> json) {
    text = json['text'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['text'] = text;
    return data;
  }
}

class ChatUser {
  dynamic userid;
  dynamic petId;
  String? name;
  String? avt;

  ChatUser({this.userid, this.petId, this.name, this.avt});

  ChatUser.fromJson(Map<String, dynamic> json) {
    userid = json['userid'];
    petId = json['pet_id'];
    name = json['name'];
    avt = json['avt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['userid'] = userid;
    data['pet_id'] = petId;
    data['name'] = name;
    data['avt'] = avt;
    return data;
  }
}
