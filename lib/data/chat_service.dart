import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hec_mobile/data/config_service.dart';
import 'package:hec_mobile/data/user_service.dart';

class ChatService {
  final ConfigService _configService = ConfigService();
  final UserService _userService = UserService();

  /// 📹 Ambil semua chat: direct dan channel
  Future<List<Map<String, dynamic>>> getAllChats() async {
    try {
      final serverUrl = await _configService.getServerUrl();
      final login = await _userService.getLoginUsername();
      final password = await _userService.getPassword();
      final apiKey = await _userService.getApiKey();

      if (serverUrl == null) {
        throw Exception("Server URL belum diatur.");
      }

      final url = Uri.parse("$serverUrl/send_request?model=discuss.channel");

      final body = jsonEncode({
        "domain": [
          ["active", "=", true],
        ],
        "fields": [
          "id",
          "name",
          "display_name",
          "channel_type",
          "description",
          "member_count",
          "last_interest_dt",
          "message_ids",
          "image_128",
          "channel_partner_ids" // ✅ GANTI: gunakan partner_ids, bukan member_ids
        ],
        "order": "last_interest_dt desc"
      });

      print("💬 [CHAT] Fetching all chats...");
      print("📤 Body: $body");

      final request = http.Request('GET', url)
        ..headers.addAll({
          "Content-Type": "application/json",
          "login": login ?? "",
          "password": password ?? "",
          "api-key": apiKey ?? "",
        })
        ..body = body;

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print("📥 [CHAT] Response (${response.statusCode}): ${response.body}");

      if (response.body.trim().startsWith("<html>")) {
        throw Exception("Server mengembalikan HTML — cek endpoint Flask.");
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map && data.containsKey("records")) {
          final records = List<Map<String, dynamic>>.from(data["records"]);
          print("✅ [CHAT] ${records.length} chat ditemukan.");
          return records;
        }
      }

      throw Exception("Gagal memuat daftar chat (${response.statusCode}).");
    } catch (e) {
      print("🚨 [CHAT] Error: $e");
      rethrow;
    }
  }
}