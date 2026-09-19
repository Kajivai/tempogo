import 'dart:async';
import 'dart:convert';

import 'package:tempogo/core/utils/api_const.dart';
import 'package:tempogo/features/home_screen/model/get_passenger_model.dart';
import 'package:tempogo/features/home_screen/model/get_rider_model.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class Websocket {
  WebSocketChannel? channel;
  bool get isConnected => channel != null;

  String? _role;

  // Broadcast streams so the Bloc can subscribe to typed nearby-list
  // updates instead of the class trying to re-listen to channel!.stream
  // (which is single-subscription and was crashing before).
  final _ridersController = StreamController<List<GetRiderModel>>.broadcast();
  final _passengersController =
      StreamController<List<GetPassengerModel>>.broadcast();

  Stream<List<GetRiderModel>> get ridersStream => _ridersController.stream;
  Stream<List<GetPassengerModel>> get passengersStream =>
      _passengersController.stream;

  /// [role] is needed so incoming "SUCCESS" nearby-list payloads can be
  /// parsed into the right typed list (riders for a PASSENGER, passengers
  /// for a RIDER) — the backend's "data" map shape is the same either way,
  /// only the entry keys differ ("rider1"/"passenger1"...).
  void connect(String token, String role) {
    if (isConnected) {
      print("Socket already connected");
      return;
    }
    _role = role;

    final cleanToken = token.replaceFirst("Bearer ", "");
    print(cleanToken);

    channel = WebSocketChannel.connect(Uri.parse(ApiConst.websocketUrl));

    channel!.sink.add(jsonEncode({"type": "AUTH", "token": cleanToken}));

    listen();
  }

  void listen() {
    channel!.stream.listen(
      (message) {
        final data = jsonDecode(message);

        switch (data["type"]) {
          case "AUTH_SUCCESS":
            print("Authenticated as ${data['role']}");
            break;

          // 🆕 Grouped nearby-list payload the backend now sends
          // (replaces the old per-user "NEARBY" messages).
          case "SUCCESS":
            _handleNearbyList(data);
            break;

          case "PASSENGER_ADDED":
            print("Passenger joined: ${data['count']}");
            break;

          case "STATUS_UPDATED":
            print(
              "Status: ${data['status']} role=${data['role']} "
              "lat=${data['lat']} lng=${data['lng']}",
            );
            break;

          case "ERROR":
            print("Error: ${data['message']}");
            break;
        }
      },
      onError: (e) {
        print("Socket error: $e");
        channel = null;
      },
      onDone: () {
        print("Socket closed");
        channel = null;
      },
    );
  }

  /// Parses { "data": { "rider1": {...}, "rider2": {...} } } (or
  /// "passenger1"/"passenger2"...) into a typed list and pushes it onto
  /// the matching stream, based on this device's own role.
  void _handleNearbyList(Map<String, dynamic> decoded) {
    print("RAW SUCCESS PAYLOAD: $decoded");
    final dataMap = (decoded["data"] as Map<String, dynamic>?) ?? {};

    if (_role == "PASSENGER") {
      final riders = dataMap.values
          .map((value) => GetRiderModel(rider: Rider.fromJson(value)))
          .toList();
      _ridersController.add(riders);
    } else if (_role == "RIDER") {
      final passengers = dataMap.values
          .map(
            (value) => GetPassengerModel(passenger: Passenger.fromJson(value)),
          )
          .toList();
      _passengersController.add(passengers);
    }
  }

  void sendLocation(double lat, double lng) {
    if (!isConnected) return;

    channel!.sink.add(
      jsonEncode({"type": "LOCATION_UPDATE", "lat": lat, "lng": lng}),
    );
  }

  void setActiveStatus(bool isActive, {double? lat, double? lng}) {
    if (!isConnected) return;

    final payload = <String, dynamic>{
      "type": "SET_STATUS",
      "status": isActive ? "ACTIVE" : "OFFLINE",
    };

    if (isActive && lat != null && lng != null) {
      payload["lat"] = lat;
      payload["lng"] = lng;
    }

    channel!.sink.add(jsonEncode(payload));
  }

  void disconnect() {
    channel?.sink.close();
    channel = null;
  }

  /// Call this when the Websocket instance itself is torn down
  /// (e.g. app-level dispose), not on every go-offline.
  void dispose() {
    _ridersController.close();
    _passengersController.close();
  }
}
