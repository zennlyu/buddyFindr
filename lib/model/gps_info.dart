import 'dart:ui';

import 'package:followcat/model/pet_info.dart';

class GPSInfo {
  PetInfo pet;
  Gps gps;

  User user;
  Image image;
  GPSInfo({this.pet, this.gps, this.user, this.image});

  GPSInfo.fromJson(Map<String, dynamic> json) {
    pet = json['pet'] != null ? new PetInfo.fromJson(json['pet']) : null;
    gps = json['gps'] != null ? new Gps.fromJson(json['gps']) : null;
    user = json['user'] != null ? new User.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.pet != null) {
      data['pet'] = this.pet.toJson();
    }
    if (this.gps != null) {
      data['gps'] = this.gps.toJson();
    }
    if (this.user != null) {
      data['user'] = this.user.toJson();
    }
    return data;
  }

  static List<GPSInfo> listFromJson(List jsonList) {
    return (jsonList?.length ?? 0) == 0
        ? []
        : jsonList.map((e) => GPSInfo.fromJson(e)).toList();
  }
}

class Gps {
  String cid;
  double lo;
  double la;
  String ts;

  Gps({this.cid, this.lo, this.la, this.ts});

  Gps.fromJson(Map<String, dynamic> json) {
    cid = json['cid'];
    lo = json['lo'];
    la = json['la'];
    ts = json['ts'];
  }

  static List<Gps> listFromJson(List jsonList) {
    return (jsonList?.length ?? 0) == 0
        ? []
        : jsonList.map((e) => Gps.fromJson(e)).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['cid'] = this.cid;
    data['lo'] = this.lo;
    data['la'] = this.la;
    data['ts'] = this.ts;
    return data;
  }
}

class User {
  String userid;
  int recvChat;

  User({this.userid, this.recvChat});

  User.fromJson(Map<String, dynamic> json) {
    userid = json['userid'];
    recvChat = json['recvChat'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['userid'] = this.userid;
    data['recvChat'] = this.recvChat;
    return data;
  }
}