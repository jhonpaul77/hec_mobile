import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:hec_mobile/data/config_service.dart';

class AttendanceService {
  final ConfigService _configService = ConfigService();

  /// 📍 Ambil lokasi & alamat lengkap + izin otomatis
  Future<Map<String, dynamic>?> getCurrentLocation({BuildContext? context}) async {
    try {
      // 🧭 Pastikan GPS aktif
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showSnack(context, "⚠️ GPS tidak aktif. Aktifkan lokasi terlebih dahulu.", Colors.orange);
        throw Exception("GPS tidak aktif");
      }

      // 🔐 Cek & minta izin lokasi
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showSnack(context, "❌ Izin lokasi ditolak.", Colors.red);
          throw Exception("Izin lokasi ditolak");
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showSnack(
          context,
          "🚫 Izin lokasi ditolak permanen. Aktifkan melalui pengaturan.",
          Colors.red,
        );
        throw Exception("Izin lokasi ditolak permanen");
      }

      // ✅ Ambil posisi
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // 🗺️ Ambil alamat dari koordinat
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      String city = "Unknown";
      String address = "Unknown Location";

      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        city = p.locality ?? p.subAdministrativeArea ?? "Unknown";
        address = [
          p.street,
          p.subLocality,
          p.locality,
          p.subAdministrativeArea,
          p.administrativeArea,
          p.postalCode,
          p.country
        ].where((e) => e != null && e.isNotEmpty).join(", ");
      }

      return {
        "latitude": position.latitude.toString(),
        "longitude": position.longitude.toString(),
        "city": city,
        "full_address": address,
      };
    } catch (e) {
      print("❌ Gagal mendapatkan lokasi: $e");
      _showSnack(context, "❌ Gagal mendapatkan lokasi: $e", Colors.red);
      return null;
    }
  }

  /// 🔑 Ambil header autentikasi
  Future<Map<String, String>> getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      "Content-Type": "application/json",
      "login": prefs.getString("loginUsername") ?? "",
      "password": prefs.getString("password") ?? "",
      "api-key": prefs.getString("apiKey") ?? "",
    };
  }

  /// 🕒 Format waktu ke UTC (Odoo format)
  String formatTime(DateTime date) {
    return DateFormat("yyyy-MM-dd HH:mm:ss").format(date.toUtc());
  }

  /// ✅ Check-in
  Future<void> checkIn(Map<String, dynamic> location) async {
    final serverUrl = await _configService.getServerUrl();
    if (serverUrl == null) throw Exception("Server belum diatur");

    final prefs = await SharedPreferences.getInstance();
    final headers = await getAuthHeaders();
    final now = DateTime.now();
    final employeeId = prefs.getInt("employee_id");

    if (employeeId == null) throw Exception("Employee ID tidak ditemukan");

    final body = {
      "fields": ["employee_id", "check_in", "in_latitude", "in_longitude", "in_city"],
      "values": {
        "employee_id": employeeId,
        "check_in": formatTime(now),
        "in_latitude": location["latitude"],
        "in_longitude": location["longitude"],
        "in_city": location["city"],
        //"x_alamat": location["full_address"],
      },
    };

    final url = Uri.parse("$serverUrl/send_request?model=hr.attendance");
    print("📡 Check-in URL: $url");
    print("📦 Body: ${jsonEncode(body)}");

    final response = await http.post(url, headers: headers, body: jsonEncode(body));
    print("📥 Response: ${response.statusCode} | ${response.body}");

    if (response.statusCode != 200 || !response.body.trim().startsWith("{")) {
      throw Exception("Server mengembalikan error: ${response.body}");
    }

    final data = jsonDecode(response.body);
    if (data["New resource"] != null && data["New resource"].isNotEmpty) {
      final id = data["New resource"][0]["id"];
      await prefs.setBool("isCheckedIn", true);
      await prefs.setInt("currentAttendanceId", id);
      print("✅ Check-in berhasil. Attendance ID: $id");
    } else {
      throw Exception("Response tidak berisi ID absensi baru");
    }
  }

  /// 🚪 Check-out
  Future<void> checkOut(Map<String, dynamic> location) async {
    final serverUrl = await _configService.getServerUrl();
    final prefs = await SharedPreferences.getInstance();
    final attendanceId = prefs.getInt("currentAttendanceId");

    if (serverUrl == null) throw Exception("Server belum diatur");
    if (attendanceId == null) throw Exception("Attendance ID tidak ditemukan");

    final headers = await getAuthHeaders();
    final now = DateTime.now();

    final body = {
      "fields": ["id", "check_out", "out_city"],
      "values": {
        "id": attendanceId.toString(),
        "check_out": formatTime(now),
        "out_city": location["city"],
        //"x_out_alamat": location["full_address"],
      },
    };

    final url = Uri.parse("$serverUrl/send_request?model=hr.attendance&Id=$attendanceId");
    print("📡 Check-out URL: $url");
    print("📦 Body: ${jsonEncode(body)}");

    final response = await http.put(url, headers: headers, body: jsonEncode(body));
    print("📥 Response: ${response.statusCode} | ${response.body}");

    if (response.statusCode == 200 && response.body.trim().startsWith("{")) {
      await prefs.setBool("isCheckedIn", false);
      await prefs.remove("currentAttendanceId");
      print("✅ Check-out berhasil");
    } else {
      throw Exception("Server Error: ${response.statusCode} | ${response.body}");
    }
  }

  /// 📢 Helper tampilkan SnackBar dari context (opsional)
  void _showSnack(BuildContext? context, String message, Color color) {
    if (context == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }
}
