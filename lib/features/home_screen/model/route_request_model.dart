class RouteRequestModel {
  Rider? rider;
  Rider? pickup;
  Rider? destination;
  int? price;

  RouteRequestModel({this.rider, this.pickup, this.destination, this.price});

  RouteRequestModel.fromJson(Map<String, dynamic> json) {
    rider = json['rider'] != null ? Rider.fromJson(json['rider']) : null;
    pickup = json['pickup'] != null ? Rider.fromJson(json['pickup']) : null;
    destination = json['destination'] != null
        ? Rider.fromJson(json['destination'])
        : null;
    price = json['price']; // ✅ include price
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['rider'] = rider?.toJson(); // ✅ always include rider object
    data['pickup'] = pickup?.toJson();
    data['destination'] = destination?.toJson();
    data['price'] = price; // ✅ include price
    return data;
  }
}

class Rider {
  double? lat;
  double? lng;

  Rider({this.lat, this.lng});

  Rider.fromJson(Map<String, dynamic> json) {
    lat = json['lat'];
    lng = json['lng'];
  }

  Map<String, dynamic> toJson() {
    return {'lat': lat, 'lng': lng};
  }
}
