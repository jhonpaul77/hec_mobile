import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  // 🔹 Key untuk SharedPreferences
  static const _keyLoggedIn = "isLoggedIn";
  static const _keyUsername = "username";
  static const _keySessionId = "session_id";
  static const _keyUserId = "user_id";

  // =====================================================
  // 🟢 1️⃣ Fungsi lama — masih bisa dipakai
  // =====================================================

  /// Simpan sesi login hanya dengan username (versi lama)
  Future<void> saveLogin(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, true);
    await prefs.setString(_keyUsername, username);
  }

  // =====================================================
  // 🟢 2️⃣ Versi baru — untuk login Odoo (pakai session_id + user_id)
  // =====================================================

  /// Simpan sesi login lengkap (username, session_id, user_id)
  Future<void> saveFullLogin({
    required String username,
    required String sessionId,
    required int userId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, true);
    await prefs.setString(_keyUsername, username);
    await prefs.setString(_keySessionId, sessionId);
    await prefs.setInt(_keyUserId, userId);
  }

  // =====================================================
  // 🟢 3️⃣ Getter & utility
  // =====================================================

  /// Cek apakah user sudah login
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoggedIn) ?? false;
  }

  /// Ambil username
  Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUsername);
  }

  /// Ambil session_id (untuk API Odoo)
  Future<String?> getSessionId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keySessionId);
  }

  /// Ambil user_id (untuk API Odoo)
  Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyUserId);
  }

  /// Logout (hapus semua data sesi)
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}

