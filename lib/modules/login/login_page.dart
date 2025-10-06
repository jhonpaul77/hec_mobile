import 'package:flutter/material.dart';
import '../../data/api_service.dart';
import '../../data/session_service.dart';
import '../home/home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _api = OdooApiService();
  final _session = SessionService();
  final _userController = TextEditingController();
  final _passController = TextEditingController();
  String _message = "";
  bool _loading = false;

  void _login() async {
    setState(() {
      _loading = true;
      _message = "";
    });

    try {
      final result = await _api.authenticate(
        db: "elang",
        login: _userController.text,
        password: _passController.text,
      );

      if (result.containsKey("error")) {
        setState(() {
          _message = "Login gagal: ${result["error"]}";
          _loading = false;
        });
      } else {
        // Simpan sesi
        await _session.saveLogin(_userController.text);

        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
        );
      }
    } catch (e) {
      setState(() {
        _message = "Login failed: $e";
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("HEC Mobile Login")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(controller: _userController, decoration: const InputDecoration(labelText: "Username")),
            TextField(controller: _passController, decoration: const InputDecoration(labelText: "Password"), obscureText: true),
            const SizedBox(height: 20),
            _loading
                ? const CircularProgressIndicator()
                : ElevatedButton(onPressed: _login, child: const Text("Login")),
            const SizedBox(height: 20),
            Text(_message, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }
}
