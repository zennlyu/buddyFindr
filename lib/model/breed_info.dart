class BreedInfo {
  List<PetIdInfo> catModels;
  List<PetIdInfo> dogModels;
  List<String> cat;
  List<String> dog;
  BreedInfo({this.cat, this.dog,this.catModels,this.dogModels});

  BreedInfo.fromJson(Map<String, dynamic> json) {
    if (json['cat'] != null) {
      catModels = <PetIdInfo>[];
      cat = <String>[];
      json['cat'].forEach((v) {
        cat.add(v['breed']);
        catModels.add(new PetIdInfo.fromJson(v));
      });
    }
    if (json['dog'] != null) {
      dogModels = <PetIdInfo>[];
      dog = <String>[];
      json['dog'].forEach((v) {
        dog.add(v['breed']);
        dogModels.add(new PetIdInfo.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['cat'] = this.cat;
    data['dog'] = this.dog;
    return data;
  }
}

class PetIdInfo {
  int id;
  String breed;

  PetIdInfo({this.id, this.breed});

  PetIdInfo.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    breed = json['breed'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['breed'] = this.breed;
    return data;
  }
}