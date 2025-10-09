import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hec_mobile/data/config_service.dart';

class UserService {
  final ConfigService _configService = ConfigService();

  /// 🔹 Login ke Odoo via konektor Flask
  /// ⚠️ PENTING: Server membaca credentials dari HEADERS, bukan query params!
  Future<Map<String, dynamic>> login(String username, String password) async {
    final serverUrl = await _configService.getServerUrl();
    final dbName = await _configService.getDatabaseName();

    print("🔐 Attempting login...");
    print("🌍 Server URL: $serverUrl");
    print("🗄️ DB Name: $dbName");
    print("👤 Username: $username");
    print("🔑 Password: $password");

    if (serverUrl == null || dbName == null) {
      return {
        "success": false,
        "message": "Server URL atau Database belum diatur"
      };
    }

    try {
      // ✅ SOLUSI: Kirim db, login, password sebagai HEADERS (seperti Postman)
      final uri = Uri.parse("$serverUrl/odoo_connect");

      print("📡 Request URL: $uri");
      print("📡 Headers: db=$dbName, login=$username, password=$password");

      final response = await http.get(
        uri,
        headers: {
          'db': dbName,
          'login': username,
          'password': password,
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout');
        },
      );

      print("🔸 Response Code: ${response.statusCode}");
      print("🔸 Response Body: ${response.body}");
      print("🔸 Response Length: ${response.body.length}");

      if (response.statusCode == 200) {
        final body = response.body.trim();
        
        // Cek apakah response HTML atau JSON
        if (body.startsWith('<') || body.startsWith('<!')) {
          print("⚠️ Server mengembalikan HTML, bukan JSON!");
          
          if (body.contains('wrong login credentials')) {
            return {
              "success": false,
              "message": "Username atau password salah"
            };
          } else {
            return {
              "success": false,
              "message": "Server mengembalikan HTML error"
            };
          }
        }

        try {
          final data = jsonDecode(body);
          print("✅ Parsed JSON: $data");

          // ✅ Cek response dari server
          if (data["Status"] == "auth successful") {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool("isLoggedIn", true);
            await prefs.setString("username", data["User"] ?? username);
            await prefs.setString("apiKey", data["api-key"] ?? "");

            print("✅ Login successful!");
            print("👤 User: ${data["User"]}");
            print("🔑 API Key: ${data["api-key"]}");

            return {
              "success": true,
              "message": "Login berhasil",
              "user": data["User"],
              "apiKey": data["api-key"]
            };
          } else {
            return {
              "success": false,
              "message": "Login gagal: ${data['Status'] ?? 'Unknown'}"
            };
          }
        } catch (e) {
          print("❌ Error parsing JSON: $e");
          return {
            "success": false,
            "message": "Response bukan JSON valid"
          };
        }
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        return {
          "success": false,
          "message": "Username atau password salah"
        };
      } else {
        return {
          "success": false,
          "message": "Server error (${response.statusCode})"
        };
      }
    } catch (e) {
      print("❌ Error: $e");
      
      String errorMessage;
      if (e.toString().contains('timeout')) {
        errorMessage = "Koneksi timeout. Periksa jaringan Anda.";
      } else if (e.toString().contains('SocketException')) {
        errorMessage = "Tidak dapat terhubung ke server. Periksa URL server.";
      } else {
        errorMessage = "Error: ${e.toString()}";
      }
      
      return {
        "success": false,
        "message": errorMessage
      };
    }
  }

  /// 🔹 METODE ALTERNATIF: Login dengan POST body JSON
  Future<Map<String, dynamic>> loginPost(String username, String password) async {
    final serverUrl = await _configService.getServerUrl();
    final dbName = await _configService.getDatabaseName();

    print("🔐 Attempting POST login...");

    if (serverUrl == null || dbName == null) {
      return {"success": false, "message": "Server belum diatur"};
    }

    try {
      final uri = Uri.parse("$serverUrl/odoo_connect");
      
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'db': dbName,
          'login': username,
          'password': password,
        },
        body: jsonEncode({
          'db': dbName,
          'login': username,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 10));

      print("🔸 POST Response Code: ${response.statusCode}");
      print("🔸 POST Response Body: ${response.body}");

      if (response.statusCode == 200 && !response.body.startsWith('<')) {
        final data = jsonDecode(response.body);
        
        if (data["Status"] == "auth successful") {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool("isLoggedIn", true);
          await prefs.setString("username", data["User"]);
          await prefs.setString("apiKey", data["api-key"]);

          return {
            "success": true,
            "message": "Login berhasil",
            "user": data["User"],
            "apiKey": data["api-key"]
          };
        }
      }

      return {"success": false, "message": "POST login gagal"};
    } catch (e) {
      print("❌ POST Error: $e");
      return {"success": false, "message": "POST Error: $e"};
    }
  }

  /// 🔹 Cek apakah user sudah login
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool("isLoggedIn") ?? false;
  }

  /// 🔹 Ambil data user dari SharedPreferences
  Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("username");
  }

  /// 🔹 Ambil API Key
  Future<String?> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("apiKey");
  }

  /// 🔹 Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    print("🚪 User logged out");
  }
}