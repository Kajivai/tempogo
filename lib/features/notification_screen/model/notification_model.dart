class NotificationModel {
  double? destinationLng;
  double? pickupLng;
  double? price;
  String? pickupName;
  int? passengerId;
  String? passengerName;
  String? passengerPhone;
  double? destinationLat;
  String? destinationName;
  double? pickupLat;
  String? type;
  String? requestId;

  double? distanceToPickupKm;
  double? etaToPickupMin;
  double? tripDistanceKm;
  double? tripDurationMin;

  // Response window in seconds (converted from either source format).
  int? responseWindowSeconds;

  // Wall-clock deadline computed once when the notification is parsed.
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
    this.responseWindowSeconds,
    this.expiresAt,
  });

  /// Parses both payload shapes:
  ///
  /// WebSocket (nested, typed values):
  ///   { "pickup": {"lat":..,"lng":..,"name":..},
  ///     "passenger": {"id":..,"name":..,"phone":..},
  ///     "price": 150.0,
  ///     "response_window_seconds": 30 }
  ///
  /// FCM data (flat strings — FCM only sends minimal fields):
  ///   { "pickup_lat": "27.57", "pickup_lng": "85.55", "pickup_name": "...",
  ///     "passenger_id": "10", "passenger_name": "...",
  ///     "request_time_min": "1" }
  NotificationModel.fromJson(Map<String, dynamic> json) {
    type = json['type']?.toString();
    requestId = json['request_id']?.toString();

    // ── pickup ──────────────────────────────────────────────────────────────
    final pickup = json['pickup'];
    if (pickup is Map) {
      // WebSocket nested shape
      pickupLat = _toDouble(pickup['lat']);
      pickupLng = _toDouble(pickup['lng']);
      pickupName = pickup['name']?.toString();
    } else {
      // FCM flat shape
      pickupLat = _toDouble(json['pickup_lat']);
      pickupLng = _toDouble(json['pickup_lng']);
      pickupName = json['pickup_name']?.toString();
    }

    // ── destination ─────────────────────────────────────────────────────────
    final dest = json['destination'];
    if (dest is Map) {
      destinationLat = _toDouble(dest['lat']);
      destinationLng = _toDouble(dest['lng']);
      destinationName = dest['name']?.toString();
    } else {
      destinationLat = _toDouble(json['destination_lat']);
      destinationLng = _toDouble(json['destination_lng']);
      destinationName = json['destination_name']?.toString();
    }

    // ── passenger ───────────────────────────────────────────────────────────
    final passenger = json['passenger'];
    if (passenger is Map) {
      passengerId = _toInt(passenger['id']);
      passengerName = passenger['name']?.toString();
      passengerPhone = passenger['phone']?.toString();
    } else {
      passengerId = _toInt(json['passenger_id']);
      passengerName = json['passenger_name']?.toString();
      passengerPhone = json['passenger_phone']?.toString();
    }

    // ── fare & distances ────────────────────────────────────────────────────
    price = _toDouble(json['price']);
    distanceToPickupKm = _toDouble(json['distance_to_pickup_km']);
    etaToPickupMin = _toDouble(json['eta_to_pickup_min']);
    tripDistanceKm = _toDouble(json['trip_distance_km']);
    tripDurationMin = _toDouble(json['trip_duration_min']);

    // ── response window ─────────────────────────────────────────────────────
    // WebSocket sends seconds; old FCM path sent minutes.
    // Normalise everything to seconds.
    if (json['response_window_seconds'] != null) {
      responseWindowSeconds = _toInt(json['response_window_seconds']);
    } else if (json['request_time_min'] != null) {
      responseWindowSeconds = (_toInt(json['request_time_min']) ?? 1) * 60;
    } else {
      responseWindowSeconds = 30; // fallback
    }

    expiresAt = DateTime.now().add(
      Duration(seconds: responseWindowSeconds ?? 30),
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type,
        'request_id': requestId,
        'pickup_lat': pickupLat,
        'pickup_lng': pickupLng,
        'pickup_name': pickupName,
        'destination_lat': destinationLat,
        'destination_lng': destinationLng,
        'destination_name': destinationName,
        'passenger_id': passengerId,
        'passenger_name': passengerName,
        'passenger_phone': passengerPhone,
        'price': price,
        'distance_to_pickup_km': distanceToPickupKm,
        'eta_to_pickup_min': etaToPickupMin,
        'trip_distance_km': tripDistanceKm,
        'trip_duration_min': tripDurationMin,
        'response_window_seconds': responseWindowSeconds,
      };

  // ── helpers ───────────────────────────────────────────────────────────────
  static double? _toDouble(dynamic v) =>
      v == null ? null : double.tryParse(v.toString());

  static int? _toInt(dynamic v) =>
      v == null ? null : int.tryParse(v.toString());
}