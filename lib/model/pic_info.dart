class PicInfo {
  String? picId;
  String? userid;
  String? cid;
  String? path;
  Location? location;

  PicInfo({this.picId, this.userid, this.cid, this.path, this.location});

  PicInfo.fromJson(Map<String, dynamic> json) {
    picId = json['picId'];
    userid = json['userid'];
    cid = json['cid'];
    path = json['path'];
    location = json['location'] != null
        ? new Location.fromJson(json['location'])
        : null;
  }

  static List<PicInfo> listFromJson(List jsonList) {
    return (jsonList.length ?? 0) == 0
        ? []
        : jsonList.map((e) => PicInfo.fromJson(e)).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['picId'] = this.picId;
    data['userid'] = this.userid;
    data['cid'] = this.cid;
    data['path'] = this.path;
    if (this.location != null) {
      data['location'] = this.location?.toJson();
    }
    return data;
  }
}

class Location {
  double? lo;
  double? la;
  int? ts; // unix seconds; the contract types it as integer

  Location({this.lo, this.la, this.ts});

  Location.fromJson(Map<String, dynamic> json) {
    lo = json['lo'];
    la = json['la'];
    final rawTs = json['ts'];
    ts = rawTs is int ? rawTs : int.tryParse(rawTs?.toString() ?? '');
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['lo'] = this.lo;
    data['la'] = this.la;
    data['ts'] = this.ts;
    return data;
  }
}
