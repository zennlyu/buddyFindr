class PetInfo {
  String? petId;
  String? name;
  String? avt;
  String? birthday;
  int? gender;
  String? breed;
  double? lo;
  double? la;
  String? weight;
  String? cert;
  String? status;
  List? photos;
  int? reward;
  int? breed_id;
  int? family; //种类，1:猫；2:狗
  String? userId;
  String? lostTs;
  int? following;
  int? follower;
  bool redDot = false; //未读红点
  bool get isDog => family == 2;
  bool? hasCollar;
  int busi = 0;

  PetInfo({
    this.hasCollar,
    this.petId,
    this.name,
    this.avt,
    this.birthday,
    this.gender,
    this.breed,
    this.lo,
    this.la,
    this.weight,
    this.cert,
    this.family,
    this.reward,
    this.userId,
    this.breed_id,
    this.lostTs,
    this.follower,
    this.following,
    this.status,
    this.photos,
  });

  PetInfo.fromJson(Map<String, dynamic> json) {
    petId = json['petId'];
    name = json['name'];
    avt = json['avt'];
    birthday = json['birthday'];
    gender = json['gender'];
    lo = json['lo'] == 0 ? 0.0 : json['lo'];
    la = json['la'] == 0 ? 0.0 : json['la'];
    breed = json['breed'].toString();
    weight = json.containsKey('weight') ? json['weight'].toString() : "0";
    cert = json['cert'];
    status = json['status'] ?? "";
    family = json['family'];
    photos = json['photos'];
    breed_id = json['breedId'];
    follower = json['follower'];
    following = json['following'];
    busi = json['busi'];
  }

  static List<PetInfo> listFromJson(List jsonList) {
    return (jsonList.length) == 0
        ? []
        : jsonList.map((e) => PetInfo.fromJson(e)).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['petId'] = petId;
    data['name'] = name;
    data['avt'] = avt;
    data['birthday'] = birthday;
    data['gender'] = gender;
    data['breed'] = breed;
    data['lo'] = lo;
    data['la'] = la;
    data['weight'] = weight;
    data['cert'] = cert;
    data['status'] = status;
    data['family'] = family;
    data['photos'] = photos;
    data['breedId'] = breed_id;
    data['busi'] = busi;
    return data;
  }

  Map<String, dynamic> toUpdateJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['avt'] = avt;
    data['birthday'] = birthday;
    data['gender'] = gender;
    data['breed_id'] = breed_id;
    data['weight'] = weight;
    data['cert'] = cert;
    data['family'] = family;
    data['photos'] = photos;
    return data;
  }
}
