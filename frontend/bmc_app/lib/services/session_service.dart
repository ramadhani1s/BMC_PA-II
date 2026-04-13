import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  // Simpan session setelah login berhasil
  static Future<void> saveSession(
    String nama,
    String role, {
    int? userId,
    String? phoneNumber,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool("isLoggedIn", true);
    await prefs.setString("nama", nama);
    await prefs.setString("role", role);
    if (userId != null) {
      await prefs.setInt("userId", userId);
    }
    if (phoneNumber != null) {
      await prefs.setString("phoneNumber", phoneNumber);
    }
  }

  // Ambil data session
  static Future<Map<String, dynamic>> getSession() async {
    final prefs = await SharedPreferences.getInstance();

    return {
      "isLoggedIn": prefs.getBool("isLoggedIn") ?? false,
      "nama": prefs.getString("nama") ?? "",
      "role": prefs.getString("role") ?? "",
      "userId": prefs.getInt("userId"),
    };
  }

  // Hapus session (Logout)
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Membersihkan semua data
  }

  // Cek apakah user sudah login
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool("isLoggedIn") ?? false;
  }

  // Ambil role user saat ini
  static Future<String> getCurrentRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("role") ?? "";
  }

  // Ambil nama user saat ini
  static Future<String> getCurrentName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("nama") ?? "";
  }

  // Ambil user ID saat ini
  static Future<int?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt("userId");
  }

  // Ambil phone number saat ini
  static Future<String?> getCurrentPhoneNumber() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("phoneNumber");
  }
}
