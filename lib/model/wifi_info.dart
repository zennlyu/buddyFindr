class WifiInfo {
  String name;
  String ssid;
  String pwd;

  WifiInfo({this.name, this.ssid, this.pwd});

  WifiInfo.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    ssid = json['ssid'];
    pwd = json['pwd'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['ssid'] = this.ssid;
    data['pwd'] = this.pwd;
    return data;
  }
}