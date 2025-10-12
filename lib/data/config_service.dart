import 'package:shared_preferences/shared_preferences.dart';

class ConfigService {
  static const _serverKey = "odoo_server_url";
  static const _dbNameKey = "odoo_db_name";

  /// 🔹 Simpan alamat server Odoo 
  Future<void> setServerUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_serverKey, url);
  }

  /// 🔹 Ambil alamat server Odoo
  Future<String?> getServerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_serverKey);
  }

  /// 🔹 Simpan nama database Odoo
  Future<void> setDatabaseName(String dbName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dbNameKey, dbName);
  }

  /// 🔹 Ambil nama database Odoo
  Future<String?> getDatabaseName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_dbNameKey);
  }

  /// 🔹 Hapus semua konfigurasi (opsional, misalnya saat logout)
  Future<void> clearConfig() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_serverKey);
    await prefs.remove(_dbNameKey);
  }
}
