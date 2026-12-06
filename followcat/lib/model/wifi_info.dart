class WifiInfo {
  String? name;
  String? ssid;
  String? pwd;

  WifiInfo({this.name, this.ssid, this.pwd});

  WifiInfo.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    ssid = json['ssid'];
    pwd = json['pwd'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['ssid'] = ssid;
    data['pwd'] = pwd;
    return data;
  }
}
