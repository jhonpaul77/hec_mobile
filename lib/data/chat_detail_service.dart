import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hec_mobile/data/config_service.dart';
import 'package:hec_mobile/data/user_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 💬 ChatDetailService
/// Fokus hanya untuk pengelolaan isi pesan di dalam satu channel.
class ChatDetailService {
  final ConfigService _configService = ConfigService();
  final UserService _userService = UserService();

  // ==========================================================
  // 🔹 Ambil isi pesan berdasarkan channel_id
  // ==========================================================
  Future<List<Map<String, dynamic>>> getMessagesByChannel(int channelId) async {
    try {
      final serverUrl = await _configService.getServerUrl();
      final login = await _userService.getLoginUsername();
      final password = await _userService.getPassword();
      final apiKey = await _userService.getApiKey();

      if (serverUrl == null) {
        throw Exception("Server URL belum diatur.");
      }

      final url = Uri.parse("$serverUrl/send_request?model=mail.message");

      final body = jsonEncode({
        "domain": [
          ["model", "=", "discuss.channel"],
          ["res_id", "=", channelId]
        ],
        "fields": ["id", "date", "author_id", "body"],
        "order": "id asc"
      });

      print("💬 [MSG] Fetching messages for channel_id=$channelId");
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

      print("📥 [MSG] Response (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200 && !response.body.startsWith("<html>")) {
        final data = jsonDecode(response.body);
        if (data["records"] != null) {
          final messages = List<Map<String, dynamic>>.from(data["records"]);
          print("✅ [MSG] ${messages.length} pesan ditemukan.");
          return messages;
        }
      }

      throw Exception("Gagal memuat pesan (status ${response.statusCode}).");
    } catch (e) {
      print("🚨 [MSG] Error: $e");
      rethrow;
    }
  }

  // ==========================================================
  // 🔹 Kirim pesan baru ke channel
  // ==========================================================
  Future<void> sendMessage(int channelId, String message) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final serverUrl = await _configService.getServerUrl();
      final login = prefs.getString("loginUsername") ?? "";
      final password = prefs.getString("password") ?? "";
      final apiKey = prefs.getString("apiKey") ?? "";

      if (serverUrl == null || serverUrl.isEmpty) {
        throw Exception("Server URL belum diatur.");
      }

      final url = Uri.parse("$serverUrl/send_request");
      final headers = {
        "Content-Type": "application/json",
        "login": login,
        "password": password,
        "api-key": apiKey,
      };

      // 🟢 Gunakan model discuss.channel dan method message_post
      final body = jsonEncode({
        "model": "discuss.channel",
        "method": "message_post",
        "args": [
          channelId,
          {
            "body": message,
            "message_type": "comment",
          }
        ]
      });

      print("📤 [MSG] Kirim pesan ke channel $channelId: $message");
      print("📤 [MSG] Body: $body");

      final response = await http.post(url, headers: headers, body: body);
      print("📥 [MSG] Response (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200) {
        if (response.body.trim().startsWith("<")) {
          throw Exception("Server error: ${response.body}");
        }
        print("✅ [MSG] Pesan berhasil dikirim!");
      } else {
        throw Exception(
          "Gagal mengirim pesan (${response.statusCode}): ${response.body}",
        );
      }
    } catch (e) {
      print("🚨 [MSG] Error saat kirim pesan: $e");
      rethrow;
    }
  }
}
