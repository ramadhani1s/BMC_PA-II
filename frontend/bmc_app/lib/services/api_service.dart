import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {

  static const String baseUrl = "http://10.0.2.2:8080";

  static Future<List> getMentors() async {

    final response = await http.get(
      Uri.parse("$baseUrl/api/mentors"),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    return [];
  }
}