import 'wifi_info.dart';

class UserInfo {
  String userid;
  String name;
  String user;
  String avt;
  String phone;
  String email;
  String birthday;
  List<WifiInfo> wifis;
  List<WifiInfo> hotspots;
  bool hasPwd;
  UserInfo({
    this.userid,
    this.name,
    this.user,
    this.avt,
    this.phone,
    this.email,
    this.birthday,
    this.wifis,
    this.hotspots,
    this.hasPwd
  });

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
        wifis.add(new WifiInfo.fromJson(v));
      });
    }
    if (json['hotspots'] != null) {
      hotspots = <WifiInfo>[];
      json['hotspots'].forEach((v) {
        hotspots.add(new WifiInfo.fromJson(v));
      });
    }

  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['userid'] = this.userid;
    data['name'] = this.name;
    data['avt'] = this.avt;
    data['user'] = this.user;
    data['phone'] = this.phone;
    data['email'] = this.email;
    data['birthday'] = this.birthday;
    data['hasPwd'] = this.hasPwd;
    if (this.wifis != null) {
      data['wifi'] = this.wifis.map((v) => v.toJson()).toList();
    }
    if (this.hotspots != null) {
      data['hotspots'] = this.hotspots.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

