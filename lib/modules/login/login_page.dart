import 'package:flutter/material.dart';
import 'package:hec_mobile/data/config_service.dart';
import 'package:hec_mobile/data/user_service.dart';
import 'package:hec_mobile/modules/home/home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _loading = false;
  final ConfigService _configService = ConfigService();
  String? _serverUrl;
  String? _dbName;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    final url = await _configService.getServerUrl();
    final db = await _configService.getDatabaseName();
    setState(() {
      _serverUrl = url ?? "Belum diset";
      _dbName = db ?? "Belum diset";
    });
  }

  Future<void> _showServerDialog() async {
    final urlController = TextEditingController(text: _serverUrl ?? "");
    final dbController = TextEditingController(text: _dbName ?? "");
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Pengaturan Server & Database"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: urlController,
              decoration: const InputDecoration(
                labelText: "Server URL",
                hintText: "Contoh: http://192.168.88.35:8050",
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: dbController,
              decoration: const InputDecoration(
                labelText: "Nama Database",
                hintText: "Contoh: elang",
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () async {
              final newUrl = urlController.text.trim();
              final newDb = dbController.text.trim();
              if (newUrl.isNotEmpty && newDb.isNotEmpty) {
                await _configService.setServerUrl(newUrl);
                await _configService.setDatabaseName(newDb);
                setState(() {
                  _serverUrl = newUrl;
                  _dbName = newDb;
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Server diubah ke: $newUrl, DB: $newDb"),
                  ),
                );
              }
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  Future<void> _login() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Username & Password wajib diisi")),
      );
      return;
    }

    setState(() => _loading = true);

    print("🔐 Attempting login...");

    final userService = UserService();
    final result = await userService.login(username, password);

    print("📥 Login result: $result");

    setState(() => _loading = false);

    if (result["success"] == true) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result["message"] ?? "Login gagal")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Login"),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: "Ganti Server",
            onPressed: _showServerDialog,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Server: ${_serverUrl ?? '-'}\nDB: ${_dbName ?? '-'}",
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: "Username",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loading ? null : _login,
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Login"),
            ),
          ],
        ),
      ),
    );
  }
}
