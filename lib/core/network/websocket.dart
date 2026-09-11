import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

class Websocket {
  WebSocketChannel? channel;

  // ✅ ADD IT HERE
  bool get isConnected => channel != null;

  void connect(String token) {
    // 🛑 Prevent multiple connections
    if (isConnected) {
      print("Socket already connected");
      return;
    }

    final cleanToken = token.replaceFirst("Bearer ", "");
    print(cleanToken);

    channel = WebSocketChannel.connect(Uri.parse('ws://192.168.1.70:8080'));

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

          case "NEARBY":
            print("Nearby user: $data");
            break;

          case "PASSENGER_ADDED":
            print("Passenger joined: ${data['count']}");
            break;

          case "STATUS_UPDATED":
            print("Status: ${data['status']}");
            break;

          case "ERROR":
            print("Error: ${data['message']}");
            break;
        }
      },
      onError: (e) {
        print("Socket error: $e");
        channel = null; // ✅ reset connection
      },
      onDone: () {
        print("Socket closed");
        channel = null; // ✅ reset connection
      },
    );
  }

  void sendLocation(double lat, double lng) {
    if (!isConnected) return;

    channel!.sink.add(
      jsonEncode({"type": "LOCATION_UPDATE", "lat": lat, "lng": lng}),
    );
  }

  void setActiveStatus(bool isActive) {
    if (!isConnected) return;

    channel!.sink.add(
      jsonEncode({
        "type": "SET_STATUS",
        "status": isActive ? "ACTIVE" : "OFFLINE",
      }),
    );
  }

  void disconnect() {
    channel?.sink.close();
    channel = null;
  }
}
