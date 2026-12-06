class OfficialInfo {
  String? pid;
  String? mid;
  String? title;
  String? body;
  String? imageUrl;
  String? ts;

  OfficialInfo(
      {this.pid, this.mid, this.title, this.body, this.imageUrl, this.ts});

  OfficialInfo.fromJson(Map<String, dynamic> json) {
    pid = json['pid'];
    mid = json['mid'];
    title = json['title'];
    body = json['body'];
    imageUrl = json['imageUrl'];
    ts = json['ts'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['pid'] = pid;
    data['mid'] = mid;
    data['title'] = title;
    data['body'] = body;
    data['imageUrl'] = imageUrl;
    data['ts'] = ts;
    return data;
  }

  static List<OfficialInfo> listFromJson(List jsonList) {
    return (jsonList.length) == 0
        ? []
        : jsonList.map((e) => OfficialInfo.fromJson(e)).toList();
  }
}
