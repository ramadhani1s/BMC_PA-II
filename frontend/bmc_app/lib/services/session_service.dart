import 'package:shared_preferences/shared_preferences.dart';

class SessionService {

  static Future<void> saveSession(String nama, String role) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool("isLoggedIn", true);
    await prefs.setString("nama", nama);
    await prefs.setString("role", role);
  }

  static Future<Map<String, dynamic>> getSession() async {
    final prefs = await SharedPreferences.getInstance();

    return {
      "isLoggedIn": prefs.getBool("isLoggedIn") ?? false,
      "nama": prefs.getString("nama") ?? "",
      "role": prefs.getString("role") ?? "",
    };
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}