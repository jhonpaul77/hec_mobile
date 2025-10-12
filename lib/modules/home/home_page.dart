import 'package:flutter/material.dart';
import 'package:hec_mobile/modules/home/home_tab/home_tab.dart';
import 'package:hec_mobile/modules/home/footer_menu/footer_menu.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  
  // 🔹 Callback untuk trigger refresh dari HomeTab
  VoidCallback? _homeTabRefreshCallback;

  List<Widget> get _pages => [
    HomeTab(
      onRefreshCallbackSet: (callback) {
        _homeTabRefreshCallback = callback;
      },
    ),
    const Center(child: Text("Pockets Tab")),
    const Center(child: Text("Transactions Tab")),
    const Center(child: Text("Cards Tab")),
    const Center(child: Text("More Tab")),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // 🔹 Callback yang dipanggil saat check-in/out terjadi
  void _onAttendanceChanged() {
    print("🔄 Attendance changed, refreshing HomeTab...");
    
    // Panggil refresh callback dari HomeTab jika ada
    _homeTabRefreshCallback?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: FooterMenu(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        onAttendanceChanged: _onAttendanceChanged, // 🔹 Pass callback
      ),
    );
  }
}