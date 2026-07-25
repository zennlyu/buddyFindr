class UserPet {
  String? userid;
  String? userName;
  String? petId;
  String? name;
  String? avt;
  String? breed;
  int? gender;
  String? lo;
  String? address;
  String? la;

  UserPet(
      {this.userid,
      this.userName,
      this.petId,
      this.name,
      this.avt,
      this.address,
      this.breed,
      this.gender,
      this.lo,
      this.la});

  UserPet.fromJson(Map<String, dynamic> json) {
    userid = json['userid'];
    userName = json['userName'];
    petId = json['petId'];
    name = json['name'];
    avt = json['avt'];
    breed = json['breed'].toString();
    gender = json['gender'];
    lo = json['lo'].toString();
    la = json['la'].toString();
  }

  static List<UserPet> listFromJson(List jsonList) {
    return (jsonList.length ?? 0) == 0
        ? []
        : jsonList.map((e) => UserPet.fromJson(e)).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['userid'] = this.userid;
    data['userName'] = this.userName;
    data['petId'] = this.petId;
    data['name'] = this.name;
    data['avt'] = this.avt;
    data['breed'] = this.breed;
    data['gender'] = this.gender;
    data['lo'] = this.lo;
    data['la'] = this.la;
    return data;
  }
}
