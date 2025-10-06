import 'dart:convert';
import 'package:http/http.dart' as http;
import 'config_service.dart';

class OdooApiService {
  final _config = ConfigService();

  Future<Map<String, dynamic>> authenticate({
    required String db,
    required String login,
    required String password,
  }) async {
    final serverUrl = await _config.getServerUrl() ?? "http://192.168.88.35:8050"; 
    final url = Uri.parse("$serverUrl/odoo_connect");

    final response = await http.get(
      url,
      headers: {
        "db": db,
        "login": login,
        "password": password,
      },
    );

    if (response.statusCode == 200) {
      try {
        return jsonDecode(response.body);
      } catch (_) {
        return {"error": "Invalid JSON", "raw": response.body};
      }
    } else {
      throw Exception("Failed to authenticate: ${response.statusCode}");
    }
  }
}
