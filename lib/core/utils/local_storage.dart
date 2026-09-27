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
    return value!;
  }

  static Future<void> removeKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}
