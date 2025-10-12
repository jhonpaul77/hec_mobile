import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hec_mobile/data/config_service.dart';
import 'package:hec_mobile/data/user_service.dart';

/// 💬 ChatService — untuk ambil daftar Direct Message (chat pribadi)
class ChatService {
  final ConfigService _configService = ConfigService();
  final UserService _userService = UserService();

  // ==========================================================
  // 1️⃣ Ambil daftar direct message (channel_type = 'chat')
  // ==========================================================
  Future<List<Map<String, dynamic>>> getDirectMessages() async {
    try {
      final serverUrl = await _configService.getServerUrl();
      final login = await _userService.getLoginUsername();
      final password = await _userService.getPassword();
      final apiKey = await _userService.getApiKey();

      if (serverUrl == null) throw Exception("Server URL belum diatur.");

      final url = Uri.parse("$serverUrl/send_request");

      // 🔹 Ambil hanya channel_type = 'chat' (direct message)
      final body = jsonEncode({
        "model": "discuss.channel",
        "method": "search_read",
        "args": [],
        "kwargs": {
          "domain": [
            ["channel_type", "=", "chat"],
            ["active", "=", true],
          ],
          "fields": [
            "id",
            "name",
            "display_name",
            "description",
            "member_count",
            "last_interest_dt",
            "message_ids",
            "image_128"
          ],
          "order": "last_interest_dt desc",
        },
      });

      print("💬 [CHAT] Fetching direct messages...");
      print("📤 Body: $body");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "login": login ?? "",
          "password": password ?? "",
          "api-key": apiKey ?? "",
        },
        body: body,
      );

      print("📥 [CHAT] Response (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200 && !response.body.startsWith("<html>")) {
        final data = jsonDecode(response.body);
        if (data["records"] != null) {
          final records = List<Map<String, dynamic>>.from(data["records"]);
          print("✅ [CHAT] ${records.length} direct message channel ditemukan.");
          return records;
        }
      }

      throw Exception("Gagal memuat daftar direct message");
    } catch (e) {
      print("🚨 [CHAT] Error: $e");
      rethrow;
    }
  }
}
