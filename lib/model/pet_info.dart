import '../data/user_data.dart';

class PetInfo {
  String petId;
  String name;
  String avt;
  String birthday;
  int gender;
  String breed;
  double lo;
  double la;
  String weight;
  String cert;
  String status = "";
  List photos = [];
  int reward;
  int breed_id;
  int family; //种类，1:猫；2:狗
  String userId;
  String lostTs;
  int following;
  int follower;
  bool redDot = false; //未读红点
  bool get isDog => family == 2;
  bool hasCollar;
  int busi = 0;


  List<String> get petWightList {
    // 猫1-40lb 狗 1-300lb
    List<String> wl = [];
    int max = isDog ? 300 : 40;
    for (int i = 1; i <= max; i++) {
      wl.add('${(i).toStringAsFixed(0)} ${UserData().confInfo.weightCompany}');
    }
    return wl;
  }

  List<String> get catWightList {
    // 猫1-40lb 狗 1-300lb
    List<String> wl = [];
    int max = 40;
    for (int i = 1; i <= max; i++) {
      wl.add('${(i).toStringAsFixed(0)} ${UserData().confInfo.weightCompany}');
    }
    return wl;
  }

  List<String> get dogWightList {
    // 猫1-40lb 狗 1-300lb
    List<String> wl = [];
    int max = 300;
    for (int i = 1; i <= max; i++) {
      wl.add('${(i).toStringAsFixed(0)} ${UserData().confInfo.weightCompany}');
    }
    return wl;
  }

  static List<String> genderList = [
    'male',
    'female',
    'male spayed',
    'female spayed'
  ];

  String get genderString {
    if (gender is int) {
      if (gender > 3) gender = 3;
      return genderList[gender];
    } else {
      return "";
    }
  }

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
    this.status,
    this.family,
    this.reward,
    this.photos,
    this.userId,
    this.breed_id,
    this.lostTs,
    this.follower,
    this.following,
    this.busi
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
    return (jsonList?.length ?? 0) == 0
        ? []
        : jsonList.map((e) => PetInfo.fromJson(e)).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['petId'] = this.petId;
    data['name'] = this.name;
    data['avt'] = this.avt;
    data['birthday'] = this.birthday;
    data['gender'] = this.gender;
    data['breed'] = this.breed;
    data['lo'] = this.lo;
    data['la'] = this.la;
    data['weight'] = this.weight;
    data['cert'] = this.cert;
    data['status'] = this.status;
    data['family'] = this.family;
    data['photos'] = this.photos;
    data['breedId'] = this.breed_id;
    data['busi'] = this.busi;
    return data;
  }

  Map<String, dynamic> toUpdateJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['avt'] = this.avt;
    data['birthday'] = this.birthday;
    data['gender'] = this.gender;
    data['breed_id'] = this.breed_id;
    data['weight'] = this.weight;
    data['cert'] = this.cert;
    data['family'] = this.family;
    data['photos'] = this.photos;
    return data;
  }
}
