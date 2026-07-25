class LostPet {
  String? petId;
  String? owner;
  String? zone;
  String? phone;
  String? email;
  String? avt;
  String? name;
  List<dynamic> photos = [];
  String? title;
  String? info;
  String? reward;
  String? lostTs;
  String? address;
  String? lo;
  String? la;

  LostPet(
      {this.petId,
      this.address,
      this.owner,
      this.zone,
      this.phone,
      this.email,
      this.avt,
      this.name,
      this.title,
      this.info,
      this.reward,
      this.lostTs,
      this.la,
      this.lo});

  LostPet.fromJson(Map<String, dynamic> json) {
    petId = json['petId'];
    owner = json['owner'];
    zone = json['zone'];
    phone = json['phone'];
    email = json['email'];
    avt = json['avt'];
    name = json['name'];
    photos = json['photos'];
    title = json['title'];
    info = json['info'];
    reward = json['reward'].toString();
    lostTs = json['lostTs'];
    lo = json['lo'].toString();
    la = json['la'].toString();
    address = json['address'];
  }

  static List<LostPet> listFromJson(List jsonList) {
    return (jsonList.length ?? 0) == 0
        ? []
        : jsonList.map((e) => LostPet.fromJson(e)).toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['petId'] = this.petId;
    data['owner'] = this.owner;
    data['zone'] = this.zone;
    data['phone'] = this.phone;
    data['email'] = this.email;
    data['avt'] = this.avt;
    data['name'] = this.name;
    data['petId'] = this.petId;
    data['name'] = this.name;
    data['photos'] = this.photos;
    data['title'] = this.title;
    data['info'] = this.info;
    data['reward'] = this.reward;
    data['lostTs'] = this.lostTs;
    data['lo'] = this.lo;
    data['la'] = this.la;
    return data;
  }
}
