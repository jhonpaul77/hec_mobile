import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hec_mobile/data/config_service.dart';

class ProfileService {
  final ConfigService _configService = ConfigService();

  /// 🔹 Ambil profil user dari server (berdasarkan user_id)
  Future<Map<String, dynamic>> getProfileData() async {
    final prefs = await SharedPreferences.getInstance();

    final serverUrl = await _configService.getServerUrl();
    final dbName = await _configService.getDatabaseName();

    final userId = prefs.getInt("user_id") ?? 0;
    final username = prefs.getString("loginUsername") ?? "";
    final password = prefs.getString("password") ?? "";
    final apiKey = prefs.getString("apiKey") ?? "";

    if (serverUrl == null || dbName == null) {
      throw Exception("❌ Server URL atau Database belum diatur di konfigurasi.");
    }

    if (userId == 0) {
      throw Exception("❌ User ID belum tersimpan, silakan login ulang.");
    }

    final url = Uri.parse("$serverUrl/send_request?model=res.users&Id=$userId");

    final headers = {
      "Content-Type": "application/json",
      "db": dbName,
      "login": username,
      "password": password,
      "api-key": apiKey,
    };

    final body = jsonEncode({
      "fields": ["name", "image_1920", "barcode", "birthday", "place_of_birth", "gender", "marital","mobile_phone", "work_email", "company_id","department_id","work_location_id", "work_phone"]
    });

    print("📡 GET Profile Request:");
    print("   URL: $url");
    print("   Headers: $headers");
    print("   Body: $body");

    final request = http.Request('GET', url)
      ..headers.addAll(headers)
      ..body = body;

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    print("📥 Response Status: ${response.statusCode}");
    print("📥 Response Body: $responseBody");

    if (response.statusCode == 200) {
      try {
        final data = jsonDecode(responseBody);
        return data;
      } catch (e) {
        throw Exception("Response bukan JSON valid: $responseBody");
      }
    } else {
      throw Exception("Server error (${response.statusCode}): $responseBody");
    }
  }

  /// 🔹 Ambil data user lokal dari SharedPreferences
  Future<Map<String, dynamic>> getLocalProfile() async {
    final prefs = await SharedPreferences.getInstance();

    final username = prefs.getString("username") ?? "";
    final userId = prefs.getInt("user_id") ?? 0;
    final apiKey = prefs.getString("apiKey") ?? "";
    final db = await _configService.getDatabaseName();

    return {
      "username": username,
      "user_id": userId,
      "apiKey": apiKey,
      "database": db ?? "",
    };
  }

  /// 🔹 Logout user (hapus semua data login)
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    print("🚪 User logged out (ProfileService)");
  }
}
