import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hec_mobile/data/attendance_service.dart';
import 'package:hec_mobile/modules/home/footer_menu/chat_page.dart';
import 'package:hec_mobile/modules/menu/menu_page_all.dart'; // ⬅️ pastikan path sesuai folder kamu

class FooterMenu extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;
  final VoidCallback? onAttendanceChanged;

  const FooterMenu({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.onAttendanceChanged,
  });

  @override
  State<FooterMenu> createState() => _FooterMenuState();
}

class _FooterMenuState extends State<FooterMenu> {
  bool isCheckedIn = false;
  bool isLoading = false;
  final AttendanceService _attendanceService = AttendanceService();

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

    setState(() => isLoading = true);
    try {
      final location = await _attendanceService.getCurrentLocation(context: context);
      if (location == null) throw Exception("Lokasi tidak ditemukan");

      if (!isCheckedIn) {
        await _attendanceService.checkIn(location);
        _showSnack("✅ Check-in berhasil!", Colors.green);
      } else {
        await _attendanceService.checkOut(location);
        _showSnack("🚪 Check-out berhasil!", Colors.red);
      }

      setState(() => isCheckedIn = !isCheckedIn);
      widget.onAttendanceChanged?.call();
    } catch (e) {
      _showSnack("❌ Error: $e", Colors.red);
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = Theme.of(context).colorScheme.primary;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, -2))],
      ),
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: widget.currentIndex,
            selectedItemColor: themeColor,
            unselectedItemColor: Colors.grey,
            onTap: (index) async {
              if (index == 3) {
                // 🟣 Chat menu
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ChatPage()),
                );
              } else if (index == 4) {
                // 🟡 More menu
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MenuPageAll()),
                );
              } else if (index != 2) {
                widget.onTap(index);
              }
            },
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
              BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: "Pockets"),
              BottomNavigationBarItem(icon: SizedBox.shrink(), label: ""),
              BottomNavigationBarItem(icon: Icon(Icons.mark_unread_chat_alt_rounded), label: "Chats"),
              BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: "More"),
            ],
          ),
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
                      color: (isCheckedIn ? Colors.red : themeColor).withOpacity(0.4),
                      blurRadius: 10,
                      spreadRadius: 3,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                    : Icon(isCheckedIn ? Icons.fingerprint_outlined: Icons.fingerprint, color: Colors.white, size: 32),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
