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
    location =
        json['location'] != null ? Location.fromJson(json['location']) : null;
  }

  static List<PicInfo> listFromJson(List jsonList) {
    return (jsonList.length) == 0
        ? []
        : jsonList.map((e) => PicInfo.fromJson(e)).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['picId'] = picId;
    data['userid'] = userid;
    data['cid'] = cid;
    data['path'] = path;
    if (location != null) {
      data['location'] = location?.toJson();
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
    final Map<String, dynamic> data = <String, dynamic>{};
    data['lo'] = lo;
    data['la'] = la;
    data['ts'] = ts;
    return data;
  }
}
