class GetRiderModel {
  Rider? rider;

  GetRiderModel({this.rider});

  GetRiderModel.fromJson(Map<String, dynamic> json) {
    rider = json['rider'] != null ? new Rider.fromJson(json['rider']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.rider != null) {
      data['rider'] = this.rider!.toJson();
    }
    return data;
  }
}

class Rider {
  int? id;
  String? fullName;
  String? email;
  String? role;
  double? lat;
  double? lng;
  String? tempoPlateNumber;

  Rider({
    this.id,
    this.fullName,
    this.email,
    this.role,
    this.lat,
    this.lng,
    this.tempoPlateNumber,
  });

  Rider.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fullName = json['full_name'];
    email = json['email'];
    role = json['role'];
    lat = json['lat'];
    lng = json['lng'];
    tempoPlateNumber = json['tempo_plate_number'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['full_name'] = this.fullName;
    data['email'] = this.email;
    data['role'] = this.role;
    data['lat'] = this.lat;
    data['lng'] = this.lng;
    data['tempo_plate_number'] = this.tempoPlateNumber;
    return data;
  }
}
