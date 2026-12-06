import 'wifi_info.dart';

class UserInfo {
  String? userid;
  String? name;
  String? user;
  String? avt;
  String? phone;
  String? email;
  String? birthday;
  List<WifiInfo>? wifis;
  List<WifiInfo>? hotspots;
  bool? hasPwd;
  UserInfo(
      {this.userid,
      this.name,
      this.user,
      this.avt,
      this.phone,
      this.email,
      this.birthday,
      this.wifis,
      this.hotspots,
      this.hasPwd});

  UserInfo.fromJson(Map<String, dynamic> json) {
    userid = json['userid'];
    name = json['name'];
    user = json['user'];
    avt = json['avt'];
    phone = json['phone'];
    email = json['email'];
    birthday = json['birthday'];
    hasPwd = json['hasPwd'];
    if (json['wifis'] != null) {
      wifis = <WifiInfo>[];
      json['wifis'].forEach((v) {
        wifis?.add(WifiInfo.fromJson(v));
      });
    }
    if (json['hotspots'] != null) {
      hotspots = <WifiInfo>[];
      json['hotspots'].forEach((v) {
        hotspots?.add(WifiInfo.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['userid'] = userid;
    data['name'] = name;
    data['avt'] = avt;
    data['user'] = user;
    data['phone'] = phone;
    data['email'] = email;
    data['birthday'] = birthday;
    data['hasPwd'] = hasPwd;
    if (wifis != null) {
      data['wifis'] = wifis?.map((v) => v.toJson()).toList();
    }
    if (hotspots != null) {
      data['hotspots'] = hotspots?.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
