import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class CheckNetwork {
  static Future<bool> checkInternet() async {
    bool connected = await InternetConnection().hasInternetAccess;
    if (connected) {
      return true;
    } else {
      return false;
    }
  }
}
