class RouteRespondModel {
  String? mode;
  double? totalDistance;
  double? totalDuration;
  Legs? legs;
  WaypointsSnapped? waypointsSnapped;

  RouteRespondModel({
    this.mode,
    this.totalDistance,
    this.totalDuration,
    this.legs,
    this.waypointsSnapped,
  });

  RouteRespondModel.fromJson(Map<String, dynamic> json) {
    mode = json['mode'];
    totalDistance = (json['total_distance'] as num?)?.toDouble();
    totalDuration = (json['total_duration'] as num?)?.toDouble();

    legs = json['legs'] != null ? Legs.fromJson(json['legs']) : null;

    waypointsSnapped = json['waypoints_snapped'] != null
        ? WaypointsSnapped.fromJson(json['waypoints_snapped'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['mode'] = mode;
    data['total_distance'] = totalDistance;
    data['total_duration'] = totalDuration;

    if (legs != null) {
      data['legs'] = legs!.toJson();
    }

    if (waypointsSnapped != null) {
      data['waypoints_snapped'] = waypointsSnapped!.toJson();
    }

    return data;
  }
}

class Legs {
  RiderToPickup? riderToPickup;
  RiderToPickup? pickupToDestination;

  Legs({this.riderToPickup, this.pickupToDestination});

  Legs.fromJson(Map<String, dynamic> json) {
    riderToPickup = json['rider_to_pickup'] != null
        ? RiderToPickup.fromJson(json['rider_to_pickup'])
        : null;

    pickupToDestination = json['pickup_to_destination'] != null
        ? RiderToPickup.fromJson(json['pickup_to_destination'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};

    if (riderToPickup != null) {
      data['rider_to_pickup'] = riderToPickup!.toJson();
    }

    if (pickupToDestination != null) {
      data['pickup_to_destination'] = pickupToDestination!.toJson();
    }

    return data;
  }
}

class RiderToPickup {
  double? distance;
  double? duration;
  List<List<double>>? polyline;

  RiderToPickup({this.distance, this.duration, this.polyline});

  RiderToPickup.fromJson(Map<String, dynamic> json) {
    distance = (json['distance'] as num?)?.toDouble();
    duration = (json['duration'] as num?)?.toDouble();

    if (json['polyline'] != null) {
      polyline = (json['polyline'] as List)
          .map(
            (e) => List<double>.from(
              (e as List).map((x) => (x as num).toDouble()),
            ),
          )
          .toList();
    }
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['distance'] = distance;
    data['duration'] = duration;
    data['polyline'] = polyline;
    return data;
  }
}

class WaypointsSnapped {
  List<double>? pickup;
  List<double>? destination;
  List<double>? rider;

  WaypointsSnapped({this.pickup, this.destination, this.rider});

  WaypointsSnapped.fromJson(Map<String, dynamic> json) {
    pickup = (json['pickup'] as List?)
        ?.map((e) => (e as num).toDouble())
        .toList();

    destination = (json['destination'] as List?)
        ?.map((e) => (e as num).toDouble())
        .toList();

    rider = (json['rider'] as List?)
        ?.map((e) => (e as num).toDouble())
        .toList();
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['pickup'] = pickup;
    data['destination'] = destination;
    data['rider'] = rider;
    return data;
  }
}
