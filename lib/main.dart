import 'package:flutter/material.dart';
import 'modules/login/login_page.dart';
import 'modules/home/home_page.dart';
import 'modules/profile/profile_page.dart'; // 🔹 Import ProfilePage
import 'data/session_service.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  await initializeDateFormatting('id_ID', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<Widget> _getStartPage() async {
    final session = SessionService();
    final loggedIn = await session.isLoggedIn();
    if (loggedIn) {
      return const HomePage();
    } else {
      return const LoginPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "HEC Mobile",
      theme: ThemeData(
        primarySwatch: Colors.purple,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6A1B9A),
        ),
      ),
      
      // 🔹 Tambahkan routes di sini
      routes: {
        '/login': (context) => const LoginPage(),
        '/home': (context) => const HomePage(),
        '/profile': (context) => const ProfilePage(), // 🔹 Route untuk profile
      },
      
      // 🔹 Gunakan onGenerateRoute untuk handle route yang tidak ada
      onGenerateRoute: (settings) {
        // Log untuk debugging
        print("🔄 Navigating to: ${settings.name}");
        
        switch (settings.name) {
          case '/profile':
            return MaterialPageRoute(
              builder: (context) => const ProfilePage(),
            );
          case '/home':
            return MaterialPageRoute(
              builder: (context) => const HomePage(),
            );
          case '/login':
            return MaterialPageRoute(
              builder: (context) => const LoginPage(),
            );
          default:
            return null;
        }
      },
      
      home: FutureBuilder<Widget>(
        future: _getStartPage(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return snapshot.data!;
        },
      ),
    );
  }
}