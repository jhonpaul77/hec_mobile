import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hec_mobile/data/config_service.dart';
import 'package:hec_mobile/data/session_service.dart';

class UserModel {
  final String name;
  final String phone;
  final String email;

  UserModel({
    required this.name,
    required this.phone,
    required this.email,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
    );
  }
}

class UserService {
  final ConfigService _config = ConfigService();
  final SessionService _session = SessionService();

  Future<UserModel?> fetchUserProfile() async {
    final userId = await _session.getUserId();
    final sessionId = await _session.getSessionId();
    final baseUrl = await _config.getServerUrl();

    if (userId == null || sessionId == null || baseUrl == null) {
      print("⚠️ Belum ada session aktif atau URL server belum diset.");
      return null;
    }

    final url = Uri.parse('$baseUrl/send_request?model=res.users&Id=$userId');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Cookie': 'session_id=$sessionId',
        },
        body: jsonEncode({
          "fields": ["name", "phone", "email"]
        }),
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body is Map && body.containsKey('result')) {
          return UserModel.fromJson(body['result']);
        } else {
          return UserModel.fromJson(body);
        }
      } else {
        print('❌ Gagal ambil data user (${response.statusCode})');
        print(response.body);
        return null;
      }
    } catch (e) {
      print('🚨 Error koneksi: $e');
      return null;
    }
  }
}
