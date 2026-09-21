class NotificationModel {
  double? destinationLng;
  double? pickupLng;
  int? price;
  String? pickupName;
  int? passengerId;
  String? passengerName;
  String? passengerPhone;
  double? destinationLat;
  String? destinationName;
  double? pickupLat;
  String? type;
  String? requestId;

  // Rider -> pickup (specific to whichever rider received this notification)
  double? distanceToPickupKm;
  double? etaToPickupMin;

  // Pickup -> destination (same for every rider on this request)
  double? tripDistanceKm;
  double? tripDurationMin;

  // Fixed response window (minutes) the rider has to accept/reject before
  // the app should treat this offer as expired. Always 1.
  int? requestTimeMin;

  // Wall-clock deadline for this request, computed once when the
  // notification is parsed (now + requestTimeMin). Used to drive the
  // countdown UI and to know when to auto-reject.
  DateTime? expiresAt;

  NotificationModel({
    this.destinationLng,
    this.pickupLng,
    this.price,
    this.pickupName,
    this.passengerId,
    this.passengerName,
    this.passengerPhone,
    this.destinationLat,
    this.destinationName,
    this.pickupLat,
    this.type,
    this.requestId,
    this.distanceToPickupKm,
    this.etaToPickupMin,
    this.tripDistanceKm,
    this.tripDurationMin,
    this.requestTimeMin,
  });

  NotificationModel.fromJson(Map<String, dynamic> json) {
    destinationLng = (json['destination_lng'] != null)
        ? double.tryParse(json['destination_lng'].toString())
        : null;

    pickupLng = (json['pickup_lng'] != null)
        ? double.tryParse(json['pickup_lng'].toString())
        : null;

    price = (json['price'] != null)
        ? int.tryParse(json['price'].toString())
        : null;

    pickupName = json['pickup_name']?.toString();

    passengerId = (json['passenger_id'] != null)
        ? int.tryParse(json['passenger_id'].toString())
        : null;

    passengerName = json['passenger_name']?.toString();
    passengerPhone = json['passenger_phone']?.toString();

    destinationLat = (json['destination_lat'] != null)
        ? double.tryParse(json['destination_lat'].toString())
        : null;

    destinationName = json['destination_name']?.toString();

    pickupLat = (json['pickup_lat'] != null)
        ? double.tryParse(json['pickup_lat'].toString())
        : null;

    type = json['type']?.toString();
    requestId = json['request_id']?.toString();

    distanceToPickupKm = (json['distance_to_pickup_km'] != null)
        ? double.tryParse(json['distance_to_pickup_km'].toString())
        : null;

    etaToPickupMin = (json['eta_to_pickup_min'] != null)
        ? double.tryParse(json['eta_to_pickup_min'].toString())
        : null;

    tripDistanceKm = (json['trip_distance_km'] != null)
        ? double.tryParse(json['trip_distance_km'].toString())
        : null;

    tripDurationMin = (json['trip_duration_min'] != null)
        ? double.tryParse(json['trip_duration_min'].toString())
        : null;

    requestTimeMin = (json['request_time_min'] != null)
        ? int.tryParse(json['request_time_min'].toString())
        : null;

    // Deadline = the moment this notification was parsed + its response
    // window (defaults to 1 minute if the field is somehow missing).
    expiresAt = DateTime.now().add(Duration(minutes: requestTimeMin ?? 1));
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['destination_lng'] = this.destinationLng;
    data['pickup_lng'] = this.pickupLng;
    data['price'] = this.price;
    data['pickup_name'] = this.pickupName;
    data['passenger_id'] = this.passengerId;
    data['passenger_name'] = this.passengerName;
    data['passenger_phone'] = this.passengerPhone;
    data['destination_lat'] = this.destinationLat;
    data['destination_name'] = this.destinationName;
    data['pickup_lat'] = this.pickupLat;
    data['type'] = this.type;
    data['request_id'] = this.requestId;
    data['distance_to_pickup_km'] = this.distanceToPickupKm;
    data['eta_to_pickup_min'] = this.etaToPickupMin;
    data['trip_distance_km'] = this.tripDistanceKm;
    data['trip_duration_min'] = this.tripDurationMin;
    data['request_time_min'] = this.requestTimeMin;
    return data;
  }
}
