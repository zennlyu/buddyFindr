import 'package:followcat/model/wifi_info.dart';

class CollarInfo {
  String? cid;
  String? userid;
  String? petId;
  int? mode;
  int? status;
  int? battery;
  num? lo;
  num? la;
  String? updateTs;
  int? visible;
  int? registered;
  List<WifiInfo>? wifis;
  List<WifiInfo>? hotspots;
  CollarNetworkInfo? networkInfo;
  String? avt;
  String? name;
  String? version;
  bool? online;
  int? batteryTip;

  CollarInfo({
    this.cid,
    this.userid,
    this.petId,
    this.mode,
    this.status,
    this.battery,
    this.lo,
    this.la,
    this.updateTs,
    this.avt,
    this.name,
    this.version,
    this.visible,
    this.registered,
    this.wifis,
    this.hotspots,
    this.batteryTip,
    this.networkInfo,
  });

  CollarInfo.fromJson(Map<String, dynamic> json) {
    cid = json['cid'];
    userid = json['userid'];
    petId = json['petId'];
    mode = json['mode'];
    status = json['status'];
    battery = json['battery'];
    lo = json['lo'];
    la = json['la'];
    avt = json['avt'];
    updateTs = json['updateTs'];
    name = json['name'];
    version = json['version'];
    visible = json['visible'];
    registered = json['registered'];
    online = json['online'];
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
    networkInfo = json['network'] != null
        ? CollarNetworkInfo.fromJson(json['network'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['cid'] = cid;
    data['userid'] = userid;
    data['petId'] = petId;
    data['mode'] = mode;
    data['status'] = status;
    data['battery'] = battery;
    data['lo'] = lo;
    data['la'] = la;
    data['updateTs'] = updateTs;
    data['avt'] = avt;
    data['name'] = name;
    data['version'] = version;
    data['visible'] = visible;
    data['online'] = online;
    data['registered'] = registered;
    if (networkInfo != null) {
      data['network'] = networkInfo?.toJson();
    }

    // data['network'] = this.network;
    // data['rssi'] = this.rssi;
    // data['rssp'] = this.rssp;

    if (wifis != null) {
      data['wifi'] = wifis?.map((v) => v.toJson()).toList();
    }
    if (hotspots != null) {
      data['hotspots'] = hotspots?.map((v) => v.toJson()).toList();
    }
    return data;
  }

  static List<CollarInfo> listFromJson(List jsonList) {
    return (jsonList.length) == 0
        ? []
        : jsonList.map((e) => CollarInfo.fromJson(e)).toList();
  }
}

class CollarNetworkInfo {
  int? type;
  CollarWifiInfo? collarWifiInfo;
  CellularInfo? cellularInfo;

  CollarNetworkInfo({this.type, this.collarWifiInfo, this.cellularInfo});

  CollarNetworkInfo.fromJson(Map<String, dynamic> json) {
    type = json['type'];
    collarWifiInfo =
        json['wifi'] != null ? CollarWifiInfo.fromJson(json['wifi']) : null;
    cellularInfo =
        json['bs'] != null ? CellularInfo.fromJson(json['bs']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['type'] = type;
    if (collarWifiInfo != null) {
      data['wifi'] = collarWifiInfo?.toJson();
    }
    if (cellularInfo != null) {
      data['bs'] = cellularInfo?.toJson();
    }

    return data;
  }
}

class CollarWifiInfo {
  String? ssid;
  int? rssi;

  CollarWifiInfo({this.ssid, this.rssi});

  CollarWifiInfo.fromJson(Map<String, dynamic> json) {
    ssid = json['ssid'];
    rssi = json['rssi'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['ssid'] = ssid;
    data['rssi'] = rssi;
    return data;
  }
}

class CellularInfo {
  String? cell_id;
  int? rsrp;

  CellularInfo({this.cell_id, this.rsrp});

  CellularInfo.fromJson(Map<String, dynamic> json) {
    cell_id = json['cell_id'];
    rsrp = json['rsrp'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['cell_id'] = cell_id;
    data['rsrp'] = rsrp;
    return data;
  }
}
