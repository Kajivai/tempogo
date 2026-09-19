class ApiConst {
  static const String baseUrl = "http://10.0.2.2/";
  static const String websocketUrl = "ws://192.168.1.70:8080";
  // static const String baseUrl = "http://192.168.1.70/";
  static const String mainPath = "${baseUrl}tempogoapi";
  static const String getCoordinates = "${mainPath}/routing/";
  static const String registerUser = "${mainPath}/register/";
  static const String login = "${mainPath}/login/";
  static const String requestRide = "${mainPath}/request_ride/";
}
