import 'package:shared_preferences/shared_preferences.dart';

class ConfigService {
  static const _serverKey = "odoo_server_url";

  /// Simpan alamat server
  Future<void> setServerUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_serverKey, url);
  }

  /// Ambil alamat server
  Future<String?> getServerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_serverKey);
  }
}
