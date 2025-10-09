import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FooterMenu extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;

  const FooterMenu({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<FooterMenu> createState() => _FooterMenuState();
}

class _FooterMenuState extends State<FooterMenu> {
  bool isCheckedIn = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCheckInStatus();
  }

  Future<void> _loadCheckInStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isCheckedIn = prefs.getBool('isCheckedIn') ?? false;
    });
  }

  Future<void> _toggleCheckIn() async {
    if (isLoading) return;

    final prefs = await SharedPreferences.getInstance();
    setState(() => isLoading = true);

    try {
      if (!isCheckedIn) {
        await _sendCheckInRequest();
        await prefs.setBool('isCheckedIn', true);
        setState(() => isCheckedIn = true);
        _showSnack("✅ Checked in successfully!", Colors.green);
      } else {
        await _sendCheckOutRequest();
        await prefs.setBool('isCheckedIn', false);
        setState(() => isCheckedIn = false);
        _showSnack("🚪 Checked out successfully!", Colors.red);
      }
    } catch (e) {
      _showSnack("❌ Failed: $e", Colors.red);
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _sendCheckInRequest() async {
    final url = Uri.parse("http://192.168.88.35:8050/send_request?model=hr.attendance");

    final now = DateTime.now();
    final formattedTime = DateFormat("yyyy-MM-dd HH:mm:ss").format(now);

    final Map<String, dynamic> body = {
      "fields": ["check_in", "in_latitude", "in_longitude", "in_city"],
      "values": {
        "check_in": formattedTime,
        "in_latitude": "143534534",
        "in_longitude": "134534534",
        "in_city": "Papua",
      }
    };

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );

    if (response.statusCode != 200) {
      throw Exception("Server error: ${response.statusCode}");
    }
  }

  Future<void> _sendCheckOutRequest() async {
    final url = Uri.parse("http://192.168.88.35:8050/send_request?model=hr.attendance");

    final now = DateTime.now();
    final formattedTime = DateFormat("yyyy-MM-dd HH:mm:ss").format(now);

    final Map<String, dynamic> body = {
      "fields": ["check_out", "out_latitude", "out_longitude", "out_city"],
      "values": {
        "check_out": formattedTime,
        "out_latitude": "143534534",
        "out_longitude": "134534534",
        "out_city": "Papua",
      }
    };

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );

    if (response.statusCode != 200) {
      throw Exception("Server error: ${response.statusCode}");
    }
  }

  void _showSnack(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = Theme.of(context).colorScheme.primary;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          // Bottom nav bar normal
          BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: widget.currentIndex,
            selectedItemColor: themeColor,
            unselectedItemColor: Colors.grey,
            showUnselectedLabels: true,
            onTap: (index) {
              if (index != 2) {
                widget.onTap(index);
              }
            },
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: "Home",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.account_balance_wallet),
                label: "Pockets",
              ),
              BottomNavigationBarItem(
                icon: SizedBox.shrink(),
                label: "",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.credit_card),
                label: "Cards",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.more_horiz),
                label: "More",
              ),
            ],
          ),

          // Tombol check in/out di tengah
          Positioned(
            top: -30,
            child: GestureDetector(
              onTap: _toggleCheckIn,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  color: isCheckedIn ? Colors.red : themeColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (isCheckedIn ? Colors.red : themeColor)
                          .withOpacity(0.4),
                      blurRadius: 10,
                      spreadRadius: 3,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      )
                    : Icon(
                        isCheckedIn ? Icons.logout : Icons.login,
                        color: Colors.white,
                        size: 32,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}