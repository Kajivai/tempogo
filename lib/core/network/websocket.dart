import 'dart:async';
import 'dart:convert';

import 'package:tempogo/core/utils/api_const.dart';
import 'package:tempogo/features/home_screen/model/get_passenger_model.dart';
import 'package:tempogo/features/home_screen/model/get_rider_model.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Live location of the OTHER person on your accepted ride.
class PeerLocation {
  final String requestId;
  final int userId;
  final String role;
  final double lat;
  final double lng;

  PeerLocation({
    required this.requestId,
    required this.userId,
    required this.role,
    required this.lat,
    required this.lng,
  });

  factory PeerLocation.fromJson(Map<String, dynamic> json) => PeerLocation(
    requestId: json['request_id']?.toString() ?? '',
    userId: (json['user_id'] as num).toInt(),
    role: json['role']?.toString() ?? '',
    lat: (json['lat'] as num).toDouble(),
    lng: (json['lng'] as num).toDouble(),
  );
}

class Websocket {
  WebSocketChannel? channel;
  bool get isConnected => channel != null;

  String? _role;

  final _ridersController = StreamController<List<GetRiderModel>>.broadcast();
  final _passengersController =
      StreamController<List<GetPassengerModel>>.broadcast();

  /// Ride lifecycle events: RIDE_ACCEPTED, RIDE_REJECTED_BY_RIDER,
  /// RIDE_CANDIDATE_TIMED_OUT, RIDE_NO_RIDERS_FOUND, RIDE_COMPLETED.
  final _rideEventsController =
      StreamController<Map<String, dynamic>>.broadcast();

  /// RIDE_REQUEST offers sent by the server via WebSocket relay (real-time).
  /// This is the primary channel for the rider notification page.
  /// FCM is only a fallback when the WebSocket is not connected.
  final _rideRequestController =
      StreamController<Map<String, dynamic>>.broadcast();

  /// Live location of the matched ride partner.
  final _peerLocationController = StreamController<PeerLocation>.broadcast();

  Stream<List<GetRiderModel>> get ridersStream => _ridersController.stream;
  Stream<List<GetPassengerModel>> get passengersStream =>
      _passengersController.stream;
  Stream<Map<String, dynamic>> get rideEventsStream =>
      _rideEventsController.stream;

  /// Stream of incoming RIDE_REQUEST payloads for the rider notification page.
  Stream<Map<String, dynamic>> get rideRequestStream =>
      _rideRequestController.stream;

  Stream<PeerLocation> get peerLocationStream => _peerLocationController.stream;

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

          // ✅ RIDER receives a new ride offer via WebSocket relay.
          // This is the real-time path — no FCM needed when app is open.
          case "RIDE_REQUEST":
            print("🚖 WS RIDE_REQUEST received: ${data['request_id']}");
            _rideRequestController.add(Map<String, dynamic>.from(data));
            break;

          // Ride lifecycle events for the passenger (and completion for both).
          case "RIDE_ACCEPTED":
          case "RIDE_REJECTED_BY_RIDER":
          case "RIDE_CANDIDATE_TIMED_OUT":
          case "RIDE_NO_RIDERS_FOUND":
          case "RIDE_COMPLETED":
            _rideEventsController.add(Map<String, dynamic>.from(data));
            break;

          case "PEER_LOCATION_UPDATE":
            _peerLocationController.add(
              PeerLocation.fromJson(Map<String, dynamic>.from(data)),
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

  void dispose() {
    _ridersController.close();
    _passengersController.close();
    _rideEventsController.close();
    _rideRequestController.close();
    _peerLocationController.close();
  }
}
