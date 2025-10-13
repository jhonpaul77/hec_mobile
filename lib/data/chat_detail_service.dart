import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hec_mobile/data/config_service.dart';
import 'package:hec_mobile/data/user_service.dart';

/// 💬 ChatDetailService - Mengelola isi pesan & pengiriman pesan
class ChatDetailService {
  final ConfigService _configService = ConfigService();
  final UserService _userService = UserService();

  // ==========================================================
  // ✅ Ambil pesan berdasarkan message_ids dari channel
  // ==========================================================
  Future<List<Map<String, dynamic>>> getMessagesByChannel(
    int channelId, 
    List<dynamic>? messageIds // ✅ TAMBAHAN: terima message_ids dari parameter
  ) async {
    try {
      final serverUrl = await _configService.getServerUrl();
      final loginUsername = await _userService.getLoginUsername();
      final password = await _userService.getPassword();
      final apiKey = await _userService.getApiKey();

      if (serverUrl == null) throw Exception("Server URL belum diatur.");

      print("💬 [MSG] Fetching messages for channel_id=$channelId");
      print("📋 Message IDs: ${messageIds?.length ?? 0} pesan");

      // ✅ Jika message_ids kosong atau null, coba fetch dari channel dulu
      if (messageIds == null || messageIds.isEmpty) {
        print("⚠️ message_ids tidak ada, fetching dari channel...");
        
        final channelUrl = Uri.parse("$serverUrl/send_request?model=discuss.channel&Id=$channelId");
        
        final channelBody = jsonEncode({
          "fields": ["message_ids"]
        });

        final channelRequest = http.Request('GET', channelUrl)
          ..headers.addAll({
            "Content-Type": "application/json",
            "login": loginUsername ?? "",
            "password": password ?? "",
            "api-key": apiKey ?? "",
          })
          ..body = channelBody;

        final channelStreamedResponse = await channelRequest.send();
        final channelResponse = await http.Response.fromStream(channelStreamedResponse);

        if (channelResponse.statusCode == 200) {
          final channelData = jsonDecode(channelResponse.body);
          messageIds = channelData["message_ids"];
          print("✅ Fetched ${(messageIds?.length ?? 0)} message_ids dari channel");
        }
      }

      // Jika masih kosong, return empty
      if (messageIds == null || messageIds.isEmpty) {
        print("⚠️ Channel tidak memiliki pesan");
        return [];
      }

      // ✅ Fetch detail pesan berdasarkan message_ids
      final messageUrl = Uri.parse("$serverUrl/send_request?model=mail.message");

      final messageBody = jsonEncode({
        "domain": [
          ["id", "in", messageIds], // ✅ Hanya ambil message_ids dari channel ini
          ["message_type", "!=", "notification"],
        ],
        "fields": ["id", "date", "author_id", "body", "message_type"],
        "order": "id asc",
        "limit": 500
      });

      print("📤 Body: $messageBody");

      final messageRequest = http.Request('GET', messageUrl)
        ..headers.addAll({
          "Content-Type": "application/json",
          "login": loginUsername ?? "",
          "password": password ?? "",
          "api-key": apiKey ?? "",
        })
        ..body = messageBody;

      final messageStreamedResponse = await messageRequest.send();
      final messageResponse = await http.Response.fromStream(messageStreamedResponse);

      print("📥 [MSG] Response Status: ${messageResponse.statusCode}");

      if (messageResponse.statusCode == 200 && !messageResponse.body.startsWith("<html>")) {
        final data = jsonDecode(messageResponse.body);
        if (data["records"] != null) {
          final messages = List<Map<String, dynamic>>.from(data["records"]);
          print("✅ [MSG] ${messages.length} pesan ditemukan untuk channel_id=$channelId");
          
          // Debug: Tampilkan beberapa pesan pertama
          if (messages.isNotEmpty) {
            final sample = messages.take(3).map((m) {
              final bodyText = (m["body"] ?? "").toString().replaceAll(RegExp(r'<[^>]*>'), '').trim();
              return {
                "id": m["id"],
                "author": m["author_id"] is List ? m["author_id"][1] : m["author_id"],
                "body": bodyText.length > 30 ? "${bodyText.substring(0, 30)}..." : bodyText
              };
            }).toList();
            print("📝 Sample: $sample");
          }
          
          return messages;
        }
      }

      throw Exception("Gagal memuat pesan (status ${messageResponse.statusCode}).");
    } catch (e) {
      print("🚨 [MSG] Error: $e");
      rethrow;
    }
  }

  // ==========================================================
  // 2️⃣ Kirim pesan baru ke channel
  // ==========================================================
  Future<void> sendMessage(int channelId, String message) async {
    try {
      final serverUrl = await _configService.getServerUrl();
      final loginUsername = await _userService.getLoginUsername();
      final password = await _userService.getPassword();
      final apiKey = await _userService.getApiKey();

      if (serverUrl == null || serverUrl.isEmpty) {
        throw Exception("Server URL belum diatur.");
      }

      final url = Uri.parse("$serverUrl/send_request");
      
      final headers = {
        "Content-Type": "application/json",
        "login": loginUsername ?? "",
        "password": password ?? "",
        "api-key": apiKey ?? "",
      };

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

      final response = await http.post(url, headers: headers, body: body);
      print("📥 [MSG] Response (${response.statusCode})");

      if (response.statusCode == 200) {
        if (response.body.trim().startsWith("<")) {
          throw Exception("Gagal mengirim pesan");
        }
        print("✅ [MSG] Pesan berhasil dikirim!");
      } else {
        throw Exception("Gagal mengirim pesan (${response.statusCode})");
      }
    } catch (e) {
      print("🚨 [MSG] Error saat kirim pesan: $e");
      rethrow;
    }
  }
}