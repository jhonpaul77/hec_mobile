import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hec_mobile/data/config_service.dart';

/// 📦 Model MenuItem
class MenuItem {
  final int id;
  final String name;
  final bool active;

  MenuItem({
    required this.id,
    required this.name,
    required this.active,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      active: json['active'] ?? true,
    );
  }
}

/// 🧩 MenuService - Ambil data menu dari Odoo
class MenuService {
  final ConfigService _configService = ConfigService();

  Future<List<MenuItem>> fetchAllMenus() async {
    final prefs = await SharedPreferences.getInstance();
    final serverUrl = await _configService.getServerUrl();
    final apiKey = prefs.getString("apiKey");
    final login = prefs.getString("loginUsername");
    final password = prefs.getString("password");

    if (serverUrl == null || apiKey == null) {
      throw Exception("Server URL atau API key belum diatur.");
    }

    final url = Uri.parse("$serverUrl/send_request?model=ir.ui.menu");
    print("🌐 Fetching menu from: $url");

    final headers = {
      "Content-Type": "application/json",
      "api-key": apiKey,
      "login": login ?? "",
      "password": password ?? "",
    };

    // ✅ Buat request GET dengan body JSON seperti di Postman
    final request = http.Request('GET', url)
      ..headers.addAll(headers)
      ..body = jsonEncode({
        "fields": ["id", "name", "active"]
      });

    // Kirim request dan tunggu response
    final streamedResponse = await request.send();
    final responseBody = await streamedResponse.stream.bytesToString();

    print("📥 Menu Response Code: ${streamedResponse.statusCode}");
    print("📥 Response Body: $responseBody");

    if (streamedResponse.statusCode == 200) {
      final data = jsonDecode(responseBody);
      if (data['records'] != null) {
        final records = (data['records'] as List)
            .map((e) => MenuItem.fromJson(e))
            .where((m) => m.active)
            .toList();
        print("✅ Loaded ${records.length} menus");
        return records;
      } else {
        throw Exception("Format JSON tidak sesuai: $responseBody");
      }
    } else {
      throw Exception(
          "Gagal memuat menu (${streamedResponse.statusCode}): $responseBody");
    }
  }
}
