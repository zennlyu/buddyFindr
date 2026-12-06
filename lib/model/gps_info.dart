import 'dart:ui';

import 'package:followcat/model/pet_info.dart';

class GPSInfo {
  PetInfo? pet;
  Gps? gps;

  User? user;
  Image? image;
  GPSInfo({this.pet, this.gps, this.user, this.image});

  GPSInfo.fromJson(Map<String, dynamic> json) {
    pet = json['pet'] != null ? PetInfo.fromJson(json['pet']) : null;
    gps = json['gps'] != null ? Gps.fromJson(json['gps']) : null;
    user = json['user'] != null ? User.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (pet != null) {
      data['pet'] = pet?.toJson();
    }
    if (gps != null) {
      data['gps'] = gps?.toJson();
    }
    if (user != null) {
      data['user'] = user?.toJson();
    }
    return data;
  }

  static List<GPSInfo> listFromJson(List jsonList) {
    return (jsonList.length) == 0
        ? []
        : jsonList.map((e) => GPSInfo.fromJson(e)).toList();
  }
}

class Gps {
  String? cid;
  double? lo;
  double? la;
  String? ts;

  Gps({this.cid, this.lo, this.la, this.ts});

  Gps.fromJson(Map<String, dynamic> json) {
    cid = json['cid'];
    lo = json['lo'];
    la = json['la'];
    ts = json['ts'];
  }

  static List<Gps> listFromJson(List jsonList) {
    return (jsonList.length) == 0
        ? []
        : jsonList.map((e) => Gps.fromJson(e)).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['cid'] = cid;
    data['lo'] = lo;
    data['la'] = la;
    data['ts'] = ts;
    return data;
  }
}

class User {
  String? userid;
  int? recvChat;

  User({this.userid, this.recvChat});

  User.fromJson(Map<String, dynamic> json) {
    userid = json['userid'];
    recvChat = json['recvChat'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['userid'] = userid;
    data['recvChat'] = recvChat;
    return data;
  }
}
