import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hec_mobile/data/config_service.dart';

/// 🔐 UserService - Mengelola autentikasi dan data user
class UserService {
  final ConfigService _configService = ConfigService();

  /// 🔹 Login ke Odoo via konektor Flask
  Future<Map<String, dynamic>> login(String username, String password) async {
    final serverUrl = await _configService.getServerUrl();
    final dbName = await _configService.getDatabaseName();

    print("🔐 Attempting login...");
    print("🌐 Server URL: $serverUrl");
    print("🗄️ DB Name: $dbName");
    print("👤 Username: $username");

    if (serverUrl == null || dbName == null) {
      return {
        "success": false,
        "message": "Server URL atau Database belum diatur"
      };
    }

    try {
      final uri = Uri.parse("$serverUrl/hec_connect");

      final response = await http.get(
        uri,
        headers: {
          'db': dbName,
          'login': username,
          'password': password,
        },
      ).timeout(const Duration(seconds: 10));

      print("📥 Response Code: ${response.statusCode}");
      print("📥 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final body = response.body.trim();

        if (body.startsWith('<')) {
          return {
            "success": false,
            "message": "Server mengembalikan HTML error"
          };
        }

        final data = jsonDecode(body);
        print("✅ Parsed JSON: $data");

        if (data["Status"] == "auth successful") {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool("isLoggedIn", true);
          await prefs.setString("username", data["User"] ?? username);
          await prefs.setString("loginUsername", username);
          await prefs.setString("apiKey", data["api-key"] ?? "");
          await prefs.setString("password", password);

          // ✅ Simpan user_id
          if (data.containsKey("user_id") && data["user_id"] != null) {
            await prefs.setInt("user_id", data["user_id"]);
            print("🆔 User ID saved: ${data["user_id"]}");
          }

          // ✅ Simpan partner_id dan partner_name
          if (data.containsKey("partner_id") && data["partner_id"] != null) {
            await prefs.setInt("partner_id", data["partner_id"]);
            print("👤 Partner ID saved: ${data["partner_id"]}");
          }
          
          if (data.containsKey("partner_name") && data["partner_name"] != null) {
            await prefs.setString("partner_name", data["partner_name"]);
            print("👤 Partner Name saved: ${data["partner_name"]}");
          }

          // ✅ Simpan employee_id dan employee_name
          if (data.containsKey("employee_id") && data["employee_id"] != null) {
            final emp = data["employee_id"];

            if (emp is int) {
              await prefs.setInt("employee_id", emp);
              print("👔 Employee ID saved (int): $emp");
            } else if (emp is String) {
              await prefs.setString("employee_id", emp);
              print("👔 Employee ID saved (string): $emp");
            } else if (emp is List && emp.length >= 2) {
              // Format Odoo array: [id, "Nama"]
              await prefs.setInt("employee_id", emp[0]);
              await prefs.setString("employee_name", emp[1]);
              print("👔 Employee ID saved: ${emp[0]} (${emp[1]})");
            }
          }

          // ✅ Simpan employee_name (jika ada sebagai field terpisah)
          if (data.containsKey("employee_name") && data["employee_name"] != null) {
            await prefs.setString("employee_name", data["employee_name"]);
            print("👔 Employee Name saved: ${data["employee_name"]}");
          }

          print("✅ Login successful!");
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
      } else {
        return {
          "success": false,
          "message": "Server error (${response.statusCode})"
        };
      }
    } catch (e) {
      print("❌ Error login: $e");
      return {"success": false, "message": e.toString()};
    }
  }

  /// 🔹 Ambil data employee dari Odoo berdasarkan ID
  Future<Map<String, dynamic>> getEmployeeData([dynamic customId]) async {
    final prefs = await SharedPreferences.getInstance();
    final serverUrl = await _configService.getServerUrl();

    // ✅ Ambil employee_id bisa int atau string
    final dynamic employeeId = customId ?? prefs.get("employee_id") ?? 1;
    final loginUsername = prefs.getString("loginUsername") ?? "";
    final password = prefs.getString("password") ?? "";
    final apiKey = prefs.getString("apiKey") ?? "";

    if (serverUrl == null) {
      throw Exception("Server URL belum diatur di konfigurasi.");
    }

    final url = Uri.parse("$serverUrl/send_request?model=hr.employee&Id=$employeeId");

    final headers = {
      "Content-Type": "application/json",
      "login": loginUsername,
      "password": password,
      "api-key": apiKey,
    };

    final body = jsonEncode({
      "fields": [
        "barcode",
        "mobile_phone",
        "email",
        "birthday",
        "company_id",
        "department_id",
        "job_id",
        "gender",
        "marital"
      ]
    });

    final request = http.Request('GET', url)
      ..headers.addAll(headers)
      ..body = body;

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    print("📥 Employee Data Response: ${response.statusCode}");
    print("📥 Body: $responseBody");

    if (response.statusCode == 200) {
      return jsonDecode(responseBody);
    } else {
      throw Exception("Server error (${response.statusCode}): $responseBody");
    }
  }

  /// ======== GETTER METHODS ========

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool("isLoggedIn") ?? false;
  }

  Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("username");
  }

  Future<String?> getLoginUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("loginUsername");
  }

  /// ✅ Ambil employee_id (bisa int atau String)
  Future<dynamic> getEmployeeId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.get("employee_id");
  }

  /// ✅ Ambil nama employee
  Future<String?> getEmployeeName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("employee_name");
  }

  /// ✅ Ambil user_id
  Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt("user_id");
  }

  /// ✅ Ambil partner_id
  Future<int?> getPartnerId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt("partner_id");
  }

  /// ✅ Ambil partner_name
  Future<String?> getPartnerName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("partner_name");
  }

  Future<String?> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("apiKey");
  }

  Future<String?> getPassword() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("password");
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    print("🚪 User logged out");
  }
}