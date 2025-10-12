import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:hec_mobile/data/user_service.dart';
import 'package:hec_mobile/data/config_service.dart';


class RiwayatService {
  final UserService _userService = UserService();
  final ConfigService _configService = ConfigService();

  /// 📋 Ambil daftar riwayat absensi berdasarkan employee_id
  Future<List<Map<String, dynamic>>> getRiwayatAbsensi() async {
    try {
      final serverUrl = await _configService.getServerUrl();
      if (serverUrl == null) throw Exception('Server URL belum diatur di konfigurasi');

      final employeeId = await _userService.getEmployeeId();
      final employeeName = await _userService.getEmployeeName();
      if (employeeId == null) throw Exception('Employee ID tidak ditemukan. Silakan login ulang.');

      final loginUsername = await _userService.getLoginUsername();
      final password = await _userService.getPassword();
      final apiKey = await _userService.getApiKey();

      final url = Uri.parse("$serverUrl/send_request?model=hr.attendance&employee_id=$employeeId");

      print("🔍 Fetching riwayat absensi: $url (Name: $employeeName)");

      final body = jsonEncode({
        "fields": [
          "id",
          "employee_id",
          "check_in",
          "check_out",
          "worked_hours",
          "in_city",
          "out_city",
          "x_alamat",
          "x_out_alamat"
        ]
      });

      final request = http.Request('GET', url)
        ..headers.addAll({
          'login': loginUsername ?? '',
          'password': password ?? '',
          'api-key': apiKey ?? '',
          'Content-Type': 'application/json',
        })
        ..body = body;

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      print("📥 Response status: ${response.statusCode}");
      print("📥 Response body: $responseBody");

      if (response.statusCode == 200) {
        if (responseBody.trim().startsWith('<html>')) {
          throw Exception('Server mengembalikan HTML Error');
        }

        final data = json.decode(responseBody);
        if (data['records'] != null && data['records'] is List) {
          final List<Map<String, dynamic>> records =
              List<Map<String, dynamic>>.from(data['records']);

          // 🔹 Sort data dari terbaru ke terlama
          records.sort((a, b) {
            final aTime = a['check_in'] ?? '';
            final bTime = b['check_in'] ?? '';
            return bTime.compareTo(aTime);
          });

          // 🔹 Tambahkan format tanggal (contoh: "Senin, 7 Oktober 2025")
          final DateFormat dayFormat = DateFormat('EEEE', 'id_ID');
          final DateFormat fullDateFormat = DateFormat('d MMMM yyyy', 'id_ID');

          for (var record in records) {
            try {
              if (record['check_in'] != null && record['check_in'] != false) {
                final date = DateTime.parse(record['check_in'].toString()).toLocal();
                final hari = dayFormat.format(date);
                final tanggal = fullDateFormat.format(date);
                record['formatted_date'] = "$hari, $tanggal";
              } else {
                record['formatted_date'] = "-";
              }
            } catch (e) {
              record['formatted_date'] = "-";
            }
          }

          print("✅ Berhasil memuat ${records.length} riwayat absensi");
          return records;
        } else {
          print("⚠️ Tidak ada data records di response");
          return [];
        }
      } else {
        throw Exception('Gagal memuat riwayat absensi: ${response.statusCode}');
      }
    } catch (e) {
      print("❌ Error di getRiwayatAbsensi: $e");
      rethrow;
    }
  }

  /// 🔍 Ambil detail absensi berdasarkan ID
  Future<Map<String, dynamic>?> getDetailAbsensi(int attendanceId) async {
    try {
      final serverUrl = await _configService.getServerUrl();
      if (serverUrl == null) throw Exception('Server URL belum diatur');

      final loginUsername = await _userService.getLoginUsername();
      final password = await _userService.getPassword();
      final apiKey = await _userService.getApiKey();

      final url = Uri.parse("$serverUrl/send_request?model=hr.attendance&Id=$attendanceId");
      print("🔍 Fetching detail absensi: $url");

      final body = jsonEncode({
        "fields": [
          "id",
          "employee_id",
          "check_in",
          "check_out",
          "worked_hours",
          "in_city",
          "out_city",
          "x_alamat",
          "x_out_alamat"
        ]
      });

      final request = http.Request('GET', url)
        ..headers.addAll({
          'login': loginUsername ?? '',
          'password': password ?? '',
          'api-key': apiKey ?? '',
          'Content-Type': 'application/json',
        })
        ..body = body;

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        if (responseBody.trim().startsWith('<html>')) {
          throw Exception('Server mengembalikan HTML Error');
        }

        final data = json.decode(responseBody);
        if (data['records'] != null &&
            data['records'] is List &&
            data['records'].isNotEmpty) {
          final record = data['records'][0];

          // Tambahkan format tanggal untuk detail juga
          if (record['check_in'] != null && record['check_in'] != false) {
            final date = DateTime.parse(record['check_in'].toString()).toLocal();
            final hari = DateFormat('EEEE', 'id_ID').format(date);
            final tanggal = DateFormat('d MMMM yyyy', 'id_ID').format(date);
            record['formatted_date'] = "$hari, $tanggal";
          }

          return record;
        }
      }

      return null;
    } catch (e) {
      print("❌ Error di getDetailAbsensi: $e");
      return null;
    }
  }
}
