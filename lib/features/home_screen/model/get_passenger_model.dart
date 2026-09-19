class GetPassengerModel {
  Passenger? passenger;

  GetPassengerModel({this.passenger});

  GetPassengerModel.fromJson(Map<String, dynamic> json) {
    passenger = json['passenger'] != null
        ? new Passenger.fromJson(json['passenger'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.passenger != null) {
      data['passenger'] = this.passenger!.toJson();
    }
    return data;
  }
}

class Passenger {
  int? id;
  String? fullName;
  String? email;
  String? role;
  double? lat;
  double? lng;

  Passenger({
    this.id,
    this.fullName,
    this.email,
    this.role,
    this.lat,
    this.lng,
  });

  Passenger.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fullName = json['full_name'];
    email = json['email'];
    role = json['role'];
    lat = json['lat'];
    lng = json['lng'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['full_name'] = this.fullName;
    data['email'] = this.email;
    data['role'] = this.role;
    data['lat'] = this.lat;
    data['lng'] = this.lng;
    return data;
  }
}
