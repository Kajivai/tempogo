// import 'dart:convert';
// import 'package:web_socket_channel/web_socket_channel.dart';

// class Websocket {
//   static WebSocketChannel? channel;

//   static void connectToServer<T>(
//     String path,
//     String token,
//     T Function(Map<String, dynamic>) fromJson,
//     Function(T model) onMessage,
//   ) {
//     if (channel != null) {
//       print("Socket already connected");
//       return;
//     }

//     print("Connecting...");

//     channel = WebSocketChannel.connect(Uri.parse('ws://10.0.2.2:8080'));

//     print("Connected");

//     channel!.sink.add(jsonEncode({"token": token}));

//     channel!.stream.listen(
//       (message) {
//         print("RAW: $message");

//         final json = jsonDecode(message);

//         final model = fromJson(json);

//         onMessage(model);
//       },
//       onError: (error) {
//         print("Socket Error: $error");
//       },
//       onDone: () {
//         print("Socket Closed");
//         channel = null;
//       },
//     );
//   }

//   static void disconnect() {
//     channel?.sink.close();
//     channel = null;
//   }
// }
