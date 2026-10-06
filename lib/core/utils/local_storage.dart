import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  static String onboard = "onboard";
  static String isLoggedIn = "isloggedin";

  static Future<void> saveBool(String key, bool value) async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    await pref.setBool(key, value);
  }

  static Future<bool> getBool(String key) async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    bool? isNewUser = pref.getBool(key);
    return isNewUser ?? false;
  }

  // String value
  static String token = "token";
  static String role = "role";
  static String email = "email";

  static Future<void> saveString(String key, String value) async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    await pref.setString(key, value);
  }

  static Future<String> getString(String key) async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString(key) ?? "";
  }

  // Int value
  static String id = "id";

  static Future<void> saveInt(String key, int value) async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    await pref.setInt(key, value);
  }

  static Future<int> getInt(String key) async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    int? value = pref.getInt(key);
    return value ?? 0;  // safe null fallback
  }

  static Future<void> removeKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
  // ── Active ride persistence ────────────────────────────────────────────────
  // Keys used to persist an in-progress ride across app restarts.
  static const String activeRideRequestId = 'active_ride_request_id';
  static const String activeRideStatus    = 'active_ride_status';
  static const String activeRideRoute     = 'active_ride_route';    // JSON string

  static Future<void> saveActiveRide({
    required String requestId,
    required String status,
    String? routeJson,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(activeRideRequestId, requestId);
    await prefs.setString(activeRideStatus,    status);
    if (routeJson != null) {
      await prefs.setString(activeRideRoute, routeJson);
    } else {
      await prefs.remove(activeRideRoute);
    }
  }

  static Future<Map<String, String?>?> getActiveRide() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(activeRideRequestId);
    if (id == null || id.isEmpty) return null;
    return {
      'request_id': id,
      'status':     prefs.getString(activeRideStatus),
      'route_json': prefs.getString(activeRideRoute),
    };
  }

  static Future<void> clearActiveRide() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(activeRideRequestId);
    await prefs.remove(activeRideStatus);
    await prefs.remove(activeRideRoute);
  }
}
