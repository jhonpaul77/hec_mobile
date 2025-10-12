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
    print("🌐 Server URL: $serverUrl");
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
      final uri = Uri.parse("$serverUrl/hec_connect");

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

      print("📥 Response Code: ${response.statusCode}");
      print("📥 Response Body: ${response.body}");
      print("📥 Response Length: ${response.body.length}");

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
            
            // Simpan username untuk display (dari response)
            await prefs.setString("username", data["User"] ?? username);
            
            // Simpan login username ASLI untuk autentikasi API (dari input)
            await prefs.setString("loginUsername", username);
            
            await prefs.setString("apiKey", data["api-key"] ?? "");
            
            // ⚠️ CATATAN: Menyimpan password plain text TIDAK AMAN untuk production!
            // Ini hanya untuk development. Di production, gunakan secure storage atau token refresh
            await prefs.setString("password", password);

            // 🆕 TAMBAHAN: Simpan employee_id dari response login
            // if (data.containsKey("employee_id") && data["employee_id"] != null) {
            //   final employeeId = data["employee_id"] is int 
            //       ? data["employee_id"] 
            //       : int.tryParse(data["employee_id"].toString()) ?? 1;
              
            //   await prefs.setInt("employee_id", employeeId);
            //   print("🆔 Employee ID saved: $employeeId");
            // } else {
            //   // 🔍 Jika tidak ada employee_id di response, fetch dari API
            //   print("⚠️ No employee_id in login response, will fetch from API");
            //   await _fetchAndSaveEmployeeId(username, password, serverUrl, dbName);
            // }

            print("✅ Login successful!");
            print("👤 Display Name: ${data["User"]}");
            print("👤 Login Username: $username");
            print("🔑 API Key: ${data["api-key"]}");
            print("🔑 Password saved: ${password.isNotEmpty ? 'YES' : 'NO'}");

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

  /// 🆕 Fetch employee_id berdasarkan username login
  Future<void> _fetchAndSaveEmployeeId(String username, String password, String serverUrl, String dbName) async {
    try {
      // Cari employee berdasarkan user login menggunakan GET request
      final url = Uri.parse("$serverUrl/send_request?model=res.users&domain=[('login','=','$username')]&fields=['employee_id']");
      
      final headers = {
        'Content-Type': 'application/json',
        'db': dbName,
        'login': username,
        'password': password,
      };

      print("🔍 Fetching employee_id for user: $username");
      print("🔍 Request URL: $url");
      
      final response = await http.get(
        url,
        headers: headers,
      ).timeout(const Duration(seconds: 10));

      print("📥 Response Status: ${response.statusCode}");
      print("📥 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("📥 User data response: $data");
        
        // Parse employee_id dari response
        int? employeeId;
        
        if (data is List && data.isNotEmpty) {
          final userData = data[0];
          if (userData['employee_id'] is List && (userData['employee_id'] as List).isNotEmpty) {
            employeeId = userData['employee_id'][0];
          } else if (userData['employee_id'] is int) {
            employeeId = userData['employee_id'];
          }
        } else if (data is Map) {
          if (data['employee_id'] is List && (data['employee_id'] as List).isNotEmpty) {
            employeeId = data['employee_id'][0];
          } else if (data['employee_id'] is int) {
            employeeId = data['employee_id'];
          }
        }

        if (employeeId != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setInt("employee_id", employeeId);
          print("✅ Employee ID saved: $employeeId");
        } else {
          print("⚠️ Could not extract employee_id from response");
        }
      }
    } catch (e) {
      print("❌ Error fetching employee_id: $e");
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
      final uri = Uri.parse("$serverUrl/hec_connect");
      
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

      print("📥 POST Response Code: ${response.statusCode}");
      print("📥 POST Response Body: ${response.body}");

      if (response.statusCode == 200 && !response.body.startsWith('<')) {
        final data = jsonDecode(response.body);
        
        if (data["Status"] == "auth successful") {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool("isLoggedIn", true);
          await prefs.setString("username", data["User"]);
          await prefs.setString("loginUsername", username);
          await prefs.setString("apiKey", data["api-key"]);
          await prefs.setString("password", password);

          // Save employee_id if available
          if (data.containsKey("employee_id")) {
            final employeeId = data["employee_id"] is int 
                ? data["employee_id"] 
                : int.tryParse(data["employee_id"].toString()) ?? 1;
            await prefs.setInt("employee_id", employeeId);
          }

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

  /// 🔹 Ambil Employee ID
  Future<int?> getEmployeeId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt("employee_id");
  }

  /// 🔹 Ambil API Key
  Future<String?> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("apiKey");
  }

  /// 🔹 Ambil Password (untuk autentikasi check-in/out)
  Future<String?> getPassword() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("password");
  }

  /// 🔹 Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    print("🚪 User logged out");
  }

  /// 🔹 Ambil data employee dari Odoo berdasarkan ID
  Future<Map<String, dynamic>> getEmployeeData([int? customId]) async {
    final prefs = await SharedPreferences.getInstance();
    final serverUrl = await _configService.getServerUrl();

    final employeeId = customId ?? prefs.getInt("employee_id") ?? 1;
    final loginUsername = prefs.getString("loginUsername") ?? "";
    final password = prefs.getString("password") ?? "";
    final apiKey = prefs.getString("apiKey") ?? "";

    if (serverUrl == null) {
      throw Exception("Server URL belum diatur di konfigurasi.");
    }

    final url =
        Uri.parse("$serverUrl/send_request?model=hr.employee&Id=$employeeId");

    final headers = {
      "Content-Type": "application/json",
      "login": loginUsername,
      "password": password,
      "api-key": apiKey,
    };

    final body = jsonEncode({
      "fields": [
        "name",
        "id",
        "barcode",
        "mobile_phone",
        "email",
        "birthday",
        "place_of_birth",
        "work_location_id",
        "company_id",
        "department_id",
        "job_id",
        "gender",
        "identification_id",
        "country_id",
        "work_phone",
        "marital"

      ]
    });

    print("📡 GET Employee Request:");
    print("   URL: $url");
    print("   Headers: $headers");
    print("   Body: $body");

    // ⚙️ Gunakan http.Request agar bisa kirim body dalam GET
    final request = http.Request('GET', url)
      ..headers.addAll(headers)
      ..body = body;

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    print("📥 Response Status: ${response.statusCode}");
    print("📥 Response Body: $responseBody");

    if (response.statusCode == 200) {
      try {
        return jsonDecode(responseBody);
      } catch (e) {
        throw Exception("Response bukan JSON valid: $responseBody");
      }
    } else {
      throw Exception(
          "Server internal error (${response.statusCode}): $responseBody");
    }
  }
/// 🔹 Ambil User ID (res.users.id)
Future<int?> getUserId() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getInt("user_id");
}

}

