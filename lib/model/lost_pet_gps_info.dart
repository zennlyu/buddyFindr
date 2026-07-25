class LostPetGpsInfo {
  String? petId;
  int? family;
  String? name;
  String? avt;
  String? phone;
  String? userId;
  String? title;
  String? breed;
  String? lostTs;
  int? gender;
  int? reward;
  double? lo;
  double? la;
  int? is_lost;
  double? distance;

  LostPetGpsInfo({
    this.petId,
    this.family,
    this.name,
    this.avt,
    this.phone,
    this.reward,
    this.lo,
    this.la,
    this.breed,
    this.gender,
    this.distance,
    this.title,
    this.userId,
    this.is_lost,
    this.lostTs,
  });

  LostPetGpsInfo.fromJson(Map<String, dynamic> json) {
    petId = json['petId'];
    userId = json['userid'];
    family = json['family'];
    name = json['name'];
    avt = json['avt'];
    phone = json['phone'];
    reward = json['reward'];
    title = json['title'];
    lo = double.parse(json['lo'].toString());
    la = double.parse(json['la'].toString());
    distance = double.parse(json['distance'].toString());
    breed = json['breed'].toString();
    gender = json['gender'];
    is_lost = json['isLost'];
    lostTs = json['lostTs'];
    // gps = json['gps'] != null ? new Gps.fromJson(json['gps']) : null;
  }

  static List<LostPetGpsInfo> listFromJson(List jsonList) {
    return (jsonList.length ?? 0) == 0
        ? []
        : jsonList.map((e) => LostPetGpsInfo.fromJson(e)).toList();
  }
}
