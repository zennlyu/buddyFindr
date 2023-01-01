class OfficialInfo {
  String pid;
  String mid;
  String title;
  String body;
  String imageUrl;
  String ts;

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
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['pid'] = this.pid;
    data['mid'] = this.mid;
    data['title'] = this.title;
    data['body'] = this.body;
    data['imageUrl'] = this.imageUrl;
    data['ts'] = this.ts;
    return data;
  }

  static List<OfficialInfo> listFromJson(List jsonList) {
    return (jsonList?.length ?? 0) == 0 ? [] : jsonList.map((e) => OfficialInfo.fromJson(e)).toList();
  }
}