import 'package:flutter/material.dart';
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
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isCheckedIn = !isCheckedIn;
    });
    await prefs.setBool('isCheckedIn', isCheckedIn);

    // 🔹 tampilkan notifikasi sukses
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isCheckedIn
                ? '✅ You have checked in successfully.'
                : '🚪 You have checked out successfully.',
          ),
          backgroundColor: isCheckedIn
              ? Theme.of(context).colorScheme.primary
              : Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
    }

    // 🔹 di sini kamu bisa panggil API Odoo untuk absensi
    // if (isCheckedIn) => AttendanceService().checkIn()
    // else => AttendanceService().checkOut()
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = Theme.of(context).colorScheme.primary;

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        // 🔹 Footer utama
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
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
                    icon: SizedBox.shrink(), // placeholder tengah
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

              // 🔹 Tombol Check In / Check Out (nongol setengah)
              Positioned(
                top: -30,
                child: GestureDetector(
                  onTap: _toggleCheckIn,
                  child: Container(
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
                    child: Icon(
                      isCheckedIn ? Icons.logout : Icons.login,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
