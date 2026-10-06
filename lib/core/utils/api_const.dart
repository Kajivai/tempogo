class ApiConst {
  static const String baseUrl = "http://10.0.2.2/";
  static const String websocketUrl = "ws://192.168.1.69:8080";

  // static const String baseUrl =
  //     "https://overuse-steadfast-jaws.ngrok-free.dev/";
  // static const String websocketUrl =
  //     "wss://overuse-steadfast-jaws.ngrok-free.dev/ws";

  // static const String baseUrl = "http://192.168.1.70/";
  static const String mainPath = "${baseUrl}tempogoapi";
  static const String getCoordinates = "${mainPath}/routing/";
  static const String registerUser = "${mainPath}/register/";
  static const String login = "${mainPath}/login/";
  static const String logout = "${mainPath}/logout/";
  static const String requestRide = "${mainPath}/request_ride/";
  static const String rejectRide = "${mainPath}/reject_ride/";
  static const String acceptRide = "${mainPath}/accept_ride/";
  static const String cancelRide = "${mainPath}/cancel_ride/";
}
