import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {

  static const String baseUrl = "http://10.0.2.2:8080";

  static Future<Map<String, dynamic>?> login(String email, String password) async {

    final response = await http.post(
      Uri.parse("$baseUrl/api/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email,
        "password": password,
      }),
    );

    print("LOGIN RESPONSE: ${response.body}");

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return null;
  }

  static Future<bool> register(String nama, String email, String password) async {

    final response = await http.post(
      Uri.parse("$baseUrl/api/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "nama": nama,
        "email": email,
        "password": password,
      }),
    );

    print("REGISTER RESPONSE: ${response.body}");

    return response.statusCode == 200;
  }

  // ================= GET USERS PENDING =================
static Future<List<dynamic>> getPendingUsers() async {
  final response = await http.get(
    Uri.parse("$baseUrl/api/users/pending"),
  );

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  }

  return [];
}

// ================= APPROVE USER =================
static Future<bool> approveUser(int id) async {
  final response = await http.put(
    Uri.parse("$baseUrl/api/users/approve/$id"),
  );

  return response.statusCode == 200;
}

// ================= REJECT USER =================
static Future<bool> rejectUser(int id) async {
  final response = await http.put(
    Uri.parse("$baseUrl/api/users/reject/$id"),
  );

  return response.statusCode == 200;
}
}