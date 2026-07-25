//     "lang": "English",  //语言，English/Chinese
//     "measure": 1,  //计量单位，0: 英制+磅; 1: 米+千克
//     "recv_offical": 1  //是否接受官方推送，0: 不接受；1: 接受
//     "recv_chat": 1  //是否接受用户消息，0: 不接受；1: 接受
class ConfInfo {
  String? lang;
  int? measure;
  int? recvOfficial;
  int? recvChat;
  int? visible;

  ConfInfo(
      {this.lang,
      this.measure,
      this.recvOfficial,
      this.recvChat,
      this.visible});

  ConfInfo.fromJson(Map<String, dynamic> json) {
    lang = json['lang'];
    measure = json['measure'];
    recvOfficial = json['recvOfficial'];
    recvChat = json['recvChat'];
    visible = json['visible'];
  }

  String get weightCompany => measure == 0 ? "lb" : 'kg'; //重量
  String get distanceCompany => measure == 0 ? "ft" : 'm'; //单位  3.281

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['lang'] = this.lang;
    data['measure'] = this.measure;
    data['recvOfficial'] = this.recvOfficial;
    data['recvChat'] = this.recvChat;
    data['visible'] = this.visible;
    return data;
  }
}
