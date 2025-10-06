import 'package:flutter/material.dart';
import 'package:hec_mobile/modules/home/home_tab.dart';
import 'package:hec_mobile/modules/home/footer_menu.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    HomeTab(),
    Center(child: Text("Pockets Tab")),
    Center(child: Text("Transactions Tab")),
    Center(child: Text("Cards Tab")),
    Center(child: Text("More Tab")),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: FooterMenu(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
