class RideRequestResponseModel {
  String? requestId;
  String? status;
  Pickup? pickup;
  Pickup? destination;
  int? price;
  int? ridersFound;
  int? ridersNotified;
  List<NearbyRiders>? nearbyRiders;

  RideRequestResponseModel({
    this.requestId,
    this.status,
    this.pickup,
    this.destination,
    this.price,
    this.ridersFound,
    this.ridersNotified,
    this.nearbyRiders,
  });

  RideRequestResponseModel.fromJson(Map<String, dynamic> json) {
    requestId = json['request_id'];
    status = json['status'];
    pickup = json['pickup'] != null
        ? new Pickup.fromJson(json['pickup'])
        : null;
    destination = json['destination'] != null
        ? new Pickup.fromJson(json['destination'])
        : null;
    price = json['price'];
    ridersFound = json['riders_found'];
    ridersNotified = json['riders_notified'];
    if (json['nearby_riders'] != null) {
      nearbyRiders = <NearbyRiders>[];
      json['nearby_riders'].forEach((v) {
        nearbyRiders!.add(new NearbyRiders.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['request_id'] = this.requestId;
    data['status'] = this.status;
    if (this.pickup != null) {
      data['pickup'] = this.pickup!.toJson();
    }
    if (this.destination != null) {
      data['destination'] = this.destination!.toJson();
    }
    data['price'] = this.price;
    data['riders_found'] = this.ridersFound;
    data['riders_notified'] = this.ridersNotified;
    if (this.nearbyRiders != null) {
      data['nearby_riders'] = this.nearbyRiders!
          .map((v) => v.toJson())
          .toList();
    }
    return data;
  }
}

class Pickup {
  double? lat;
  double? lng;
  String? name;

  Pickup({this.lat, this.lng, this.name});

  Pickup.fromJson(Map<String, dynamic> json) {
    lat = json['lat'];
    lng = json['lng'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['lat'] = this.lat;
    data['lng'] = this.lng;
    data['name'] = this.name;
    return data;
  }
}

class NearbyRiders {
  int? id;
  double? distanceKm;
  double? lat;
  double? lng;
  String? name;
  String? vehiclePlateNumber;

  NearbyRiders({
    this.id,
    this.distanceKm,
    this.lat,
    this.lng,
    this.name,
    this.vehiclePlateNumber,
  });

  NearbyRiders.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    distanceKm = json['distance_km'];
    lat = json['lat'];
    lng = json['lng'];
    name = json['name'];
    vehiclePlateNumber = json['vehicle_plate_number'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['distance_km'] = this.distanceKm;
    data['lat'] = this.lat;
    data['lng'] = this.lng;
    data['name'] = this.name;
    data['vehicle_plate_number'] = this.vehiclePlateNumber;
    return data;
  }
}
