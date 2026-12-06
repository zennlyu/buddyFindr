class ZoneInfo {
  String? country;
  String? zone;

  ZoneInfo({this.country, this.zone});

  ZoneInfo.fromJson(Map<String, dynamic> json) {
    country = json['en'];
    zone = json['zone'];
  }
  static List<ZoneInfo> listFromJson(List jsonList) {
    return (jsonList.length) == 0
        ? []
        : jsonList.map((e) => ZoneInfo.fromJson(e)).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['country'] = country;
    data['zone'] = zone;
    return data;
  }

  @override
  String toString() {
    return '$country  $zone';
  }
}
