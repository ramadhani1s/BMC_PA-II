import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ApiService {
  // ============================================================
  // AUTO-SWITCH between Emulator & Real Device
  // ============================================================
  // Change USE_EMULATOR in: lib/config/api_config.dart
  // - true = Emulator (10.0.2.2:8080)
  // - false = Real Device (LAPTOP_IP:8080)
  static String get baseUrl => ApiConfig.baseUrl;

  // ================= REGISTER (Siswa - LENGKAP) =================
  static Future<bool> registerSiswa({
    required String nama,
    required String email,
    required String password,
    required String phoneNumber,
    required String kelas,
    required String asalSekolah,
    required String alamatSiswa,
    required String namaAyah,
    required String pekerjaanAyah,
    required String phoneAyah,
    required String alamatAyah,
    required String namaIbu,
    required String pekerjaanIbu,
    required String phoneIbu,
    required String alamatIbu,
    String? fotoTandaTangan,
    String? tandaTanganOtp,
    bool persetujuanLogin = false,
  }) async {
    try {
      final payload = {
        "nama": nama,
        "email": email,
        "password": password,
        "phone_number": phoneNumber,
        "kelas": kelas,
        "asal_sekolah": asalSekolah,
        "alamat_siswa": alamatSiswa,
        "foto_tanda_tangan": fotoTandaTangan,
        "persetujuan_login": persetujuanLogin,
        "tanda_tangan_otp": tandaTanganOtp,
        "nama_ayah": namaAyah,
        "pekerjaan_ayah": pekerjaanAyah,
        "phone_ayah": phoneAyah,
        "alamat_ayah": alamatAyah,
        "nama_ibu": namaIbu,
        "pekerjaan_ibu": pekerjaanIbu,
        "phone_ibu": phoneIbu,
        "alamat_ibu": alamatIbu,
      };

      print("📤 REGISTER SISWA - Sending Complete Data:");
      print("   Nama: $nama");
      print("   Email: $email");
      print("   Kelas: $kelas");
      print("   Sekolah: $asalSekolah");
      print("   Ayah: $namaAyah");
      print("   Ibu: $namaIbu");

      final response = await http.post(
        Uri.parse("$baseUrl/api/register"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload),
      );

      print("🔹 REGISTER STATUS CODE: ${response.statusCode}");
      print("🔹 REGISTER RESPONSE: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("🚨 EXCEPTION saat registerSiswa: $e");
      return false;
    }
  }

  // ================= REGISTER (Siswa) - OLD METHOD (Deprecated) =================
  @deprecated
  static Future<bool> register(
    String nama,
    String email,
    String password,
    String phoneNumber,
  ) async {
    try {
      final payload = {
        "nama": nama,
        "email": email,
        "password": password,
        "phone_number": phoneNumber,
      };

      print("📤 Sending Register Request:");
      print("   Nama: $nama");
      print("   Email: $email");
      print("   Phone: $phoneNumber");

      final response = await http.post(
        Uri.parse("$baseUrl/api/register"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload),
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
  static Future<Map<String, dynamic>?> login(
    String email,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/api/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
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
      final response = await http.put(
        Uri.parse("$baseUrl/api/users/approve/$id"),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("🚨 EXCEPTION saat approve: $e");
      return false;
    }
  }

  // ================= REJECT USER =================
  static Future<bool> rejectUser(int id) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/api/users/reject/$id"),
      );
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
  static Future<bool> addMentor(
    String nama,
    String email,
    String password,
    String subject,
  ) async {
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
          "admin_id":
              1, // Hardcoded untuk sekarang, akan diganti dengan session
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

  // ================= GENERATE VA (Siswa - Create Payment) =================
  static Future<Map<String, dynamic>?> generateVA({
    required int userId,
    required int amount,
    required String packageName,
    required String paymentMethod,
    required String phoneNumber,
  }) async {
    try {
      final payload = {
        "user_id": userId,
        "amount": amount,
        "package_name": packageName,
        "payment_method": paymentMethod,
        "phone_number": phoneNumber,
      };

      print("📤 Sending Generate VA Request:");
      print("   User ID: $userId");
      print("   Amount: $amount");
      print("   Package: $packageName");
      print("   Phone: $phoneNumber");

      final response = await http.post(
        Uri.parse("$baseUrl/api/generate-va"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload),
      );

      print("🔹 GENERATE VA STATUS CODE: ${response.statusCode}");
      print("🔹 GENERATE VA RESPONSE: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print("🚨 EXCEPTION saat generateVA: $e");
      return null;
    }
  }

  // ================= GET PENDING REGISTRATIONS (Admin Dashboard) =================
  static Future<List<dynamic>> getPendingRegistrations() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/api/pending-registrations"),
        headers: {"Content-Type": "application/json"},
      );

      print("🔹 PENDING REGISTRATIONS STATUS CODE: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("✅ Response data: $data");

        // Handle different response formats
        List<dynamic> registrations = [];
        if (data is List) {
          registrations = data;
        } else if (data is Map && data.containsKey('data')) {
          registrations = data['data'] is List ? data['data'] : [];
        }

        print("✅ Got ${registrations.length} pending registrations");
        return registrations;
      }
      return [];
    } catch (e) {
      print("🚨 EXCEPTION saat getPendingRegistrations: $e");
      return [];
    }
  }

  // ================= APPROVE REGISTRATION (Admin) =================
  static Future<bool> approveRegistration(String userId) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/api/approve-registration/$userId"),
        headers: {"Content-Type": "application/json"},
      );

      print("🔹 APPROVE REGISTRATION STATUS CODE: ${response.statusCode}");
      print("🔹 APPROVE REGISTRATION RESPONSE: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("🚨 EXCEPTION saat approveRegistration: $e");
      return false;
    }
  }

  // ================= REJECT REGISTRATION (Admin) =================
  static Future<bool> rejectRegistration(String userId) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/api/reject-registration/$userId"),
        headers: {"Content-Type": "application/json"},
      );

      print("🔹 REJECT REGISTRATION STATUS CODE: ${response.statusCode}");
      print("🔹 REJECT REGISTRATION RESPONSE: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("🚨 EXCEPTION saat rejectRegistration: $e");
      return false;
    }
  }

  // ================= GET DASHBOARD STATS =================
  static Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/api/admin/dashboard/stats"),
        headers: {"Content-Type": "application/json"},
      );

      print("🔹 DASHBOARD STATS STATUS CODE: ${response.statusCode}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {};
    } catch (e) {
      print("🚨 EXCEPTION saat getDashboardStats: $e");
      return {};
    }
  }

  // ================= COMPLETE PAYMENT (Admin verify) =================
  static Future<bool> completePayment(String userId) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/api/complete-payment/$userId"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "admin_id": 1, // Default admin ID (kan dari session nanti)
          "notes": "Pembayaran diverifikasi melalui admin dashboard",
        }),
      );

      print("🔹 COMPLETE PAYMENT STATUS CODE: ${response.statusCode}");
      print("🔹 COMPLETE PAYMENT RESPONSE: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("🚨 EXCEPTION saat completePayment: $e");
      return false;
    }
  }
}
