import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://10.0.2.2:8080";

  // ================= REGISTER (Siswa) =================
  static Future<bool> register(String nama, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/register"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nama": nama,
          "email": email,
          "password": password,
        }),
      );

      print("🔹 REGISTER STATUS CODE: ${response.statusCode}");
      print("🔹 REGISTER RESPONSE: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("🚨 EXCEPTION saat register: $e");
      return false;
    }
  }

  // ================= LOGIN =================
  static Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );

      print("🔹 LOGIN STATUS CODE: ${response.statusCode}");
      print("🔹 LOGIN RESPONSE: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print("🚨 EXCEPTION saat login: $e");
      return null;
    }
  }

  // ================= GET PENDING USERS =================
  static Future<List<dynamic>> getPendingUsers() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/api/users/pending"));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      print("🚨 EXCEPTION saat getPendingUsers: $e");
      return [];
    }
  }

  // ================= APPROVE USER =================
  static Future<bool> approveUser(int id) async {
    try {
      final response = await http.put(Uri.parse("$baseUrl/api/users/approve/$id"));
      return response.statusCode == 200;
    } catch (e) {
      print("🚨 EXCEPTION saat approve: $e");
      return false;
    }
  }

  // ================= REJECT USER =================
  static Future<bool> rejectUser(int id) async {
    try {
      final response = await http.put(Uri.parse("$baseUrl/api/users/reject/$id"));
      return response.statusCode == 200;
    } catch (e) {
      print("🚨 EXCEPTION saat reject: $e");
      return false;
    }
  }

  // ================= CHECK STATUS =================
  static Future<String?> checkStatus(String email) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/check-status"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['status'];
      }
      return null;
    } catch (e) {
      print("🚨 EXCEPTION saat checkStatus: $e");
      return null;
    }
  }

  // ================= ADD MENTOR (PENTING!) =================
  static Future<bool> addMentor(String nama, String email, String password, String subject) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/mentors"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nama": nama,
          "email": email,
          "password": password,
          "subject": subject,
        }),
      );

      print("🔹 ADD MENTOR STATUS CODE: ${response.statusCode}");
      print("🔹 ADD MENTOR RESPONSE: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("🚨 EXCEPTION saat addMentor: $e");
      return false;
    }
  }

  // ================= GET PENDING PAYMENTS (Admin) =================
  static Future<List<dynamic>> getPendingPayments() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/api/pending-payments"),
        headers: {"Content-Type": "application/json"},
      );

      print("🔹 GET PENDING PAYMENTS STATUS CODE: ${response.statusCode}");
      print("🔹 GET PENDING PAYMENTS RESPONSE: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      print("🚨 EXCEPTION saat getPendingPayments: $e");
      return [];
    }
  }

  // ================= VERIFY PAYMENT (Admin) =================
  static Future<bool> verifyPayment(int userId, String notes) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/api/complete-payment/$userId"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "admin_id": 1, // Hardcoded untuk sekarang, akan diganti dengan session
          "notes": notes,
        }),
      );

      print("🔹 VERIFY PAYMENT STATUS CODE: ${response.statusCode}");
      print("🔹 VERIFY PAYMENT RESPONSE: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("🚨 EXCEPTION saat verifyPayment: $e");
      return false;
    }
  }
}