import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:hec_mobile/data/user_service.dart';

class HomeHeader extends StatefulWidget {
  final File? profileImage;
  final VoidCallback? onImagePick;
  final VoidCallback? onNotificationTap;

  const HomeHeader({
    super.key,
    this.profileImage,
    this.onImagePick,
    this.onNotificationTap,
  });

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> with SingleTickerProviderStateMixin {
  String? userName;
  bool loading = true;

  String jamMasuk = "--:--";
  String jamPulang = "--:--";
  String statusHariIni = "Belum Absen";
  String lokasiMasuk = "-";
  String lokasiPulang = "-";
  Color statusColor = Colors.orange;
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _loadUser();
    _loadAttendanceData();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    try {
      final userService = UserService();
      final username = await userService.getUsername();
      
      if (mounted) {
        setState(() {
          userName = username ?? "User";
          loading = false;
        });
      }
      
      print("✅ User loaded in HomeHeader: $userName");
    } catch (e) {
      print("❌ Error ambil user di HomeHeader: $e");
      if (mounted) {
        setState(() {
          userName = "Guest";
          loading = false;
        });
      }
    }
  }

  Future<void> _loadAttendanceData() async {
    final prefs = await SharedPreferences.getInstance();
    
    final isCheckedIn = prefs.getBool('isCheckedIn') ?? false;
    final checkInTime = prefs.getString('checkInTime');
    final checkInCity = prefs.getString('checkInCity');
    final checkOutTime = prefs.getString('checkOutTime');
    final checkOutCity = prefs.getString('checkOutCity');

    if (mounted) {
      setState(() {
        if (checkInTime != null) {
          jamMasuk = _formatTime(checkInTime);
          lokasiMasuk = checkInCity ?? "-";
        } else {
          jamMasuk = "--:--";
          lokasiMasuk = "-";
        }
        
        if (checkOutTime != null) {
          jamPulang = _formatTime(checkOutTime);
          lokasiPulang = checkOutCity ?? "-";
        } else {
          jamPulang = "--:--";
          lokasiPulang = "-";
        }
        
        if (checkOutTime != null) {
          statusHariIni = "Sudah Pulang";
          statusColor = const Color(0xFF2196F3);
        } else if (isCheckedIn && checkInTime != null) {
          statusHariIni = "Sedang Bekerja";
          statusColor = const Color(0xFF4CAF50);
        } else if (checkInTime != null && !isCheckedIn) {
          statusHariIni = "Belum Check-out";
          statusColor = const Color(0xFFFF9800);
        } else {
          statusHariIni = "Belum Absen";
          statusColor = const Color(0xFFF44336);
        }
      });
    }

    print("📊 HomeHeader Attendance Data Loaded:");
    print("   Check-in: $jamMasuk ($lokasiMasuk)");
    print("   Check-out: $jamPulang ($lokasiPulang)");
    print("   Status: $statusHariIni");
  }

  String _formatTime(String utcTimeString) {
    try {
      final utcTime = DateTime.parse(utcTimeString);
      final localTime = utcTime.toLocal();
      return DateFormat('HH:mm').format(localTime);
    } catch (e) {
      return "--:--";
    }
  }

  String _getInitials(String name) {
    List<String> names = name.trim().split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'U';
  }

  @override
  Widget build(BuildContext context) {
    final currentDate = DateTime.now();
    final formattedDate =
        "${_getDayName(currentDate.weekday)}, ${currentDate.day} ${_getMonthName(currentDate.month)} ${currentDate.year}";

    return SliverAppBar(
      pinned: true,
      expandedHeight: 320,
      backgroundColor: const Color(0xFF7B2CBF),
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF7B2CBF),
                Color(0xFF9D4EDD),
                Color(0xFFC77DFF),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: -80,
                right: -80,
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.08),
                  ),
                ),
              ),
              Positioned(
                top: 50,
                right: 30,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),
              Positioned(
                bottom: -40,
                left: -40,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.06),
                  ),
                ),
              ),
              
              SafeArea(
                child: loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      )
                    : FadeTransition(
                        opacity: _fadeAnimation,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Hallo, ${userName ?? 'User'} 👋",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 0.3,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.calendar_today,
                                              size: 13,
                                              color: Colors.white.withOpacity(0.9),
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                formattedDate,
                                                style: TextStyle(
                                                  color: Colors.white.withOpacity(0.9),
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  
                                  Container(
                                    margin: const EdgeInsets.only(right: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Stack(
                                      children: [
                                        IconButton(
                                          onPressed: widget.onNotificationTap ?? () {
                                            print("🔔 Notifikasi diklik");
                                          },
                                          icon: const Icon(
                                            Icons.notifications_outlined,
                                            color: Colors.white,
                                            size: 24,
                                          ),
                                        ),
                                        Positioned(
                                          right: 10,
                                          top: 10,
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: const BoxDecoration(
                                              color: Color(0xFFFF5252),
                                              shape: BoxShape.circle,
                                            ),
                                            constraints: const BoxConstraints(
                                              minWidth: 18,
                                              minHeight: 18,
                                            ),
                                            child: const Text(
                                              "6",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  
                                  GestureDetector(
                                    onTap: widget.onImagePick,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 3,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.2),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Stack(
                                        children: [
                                          CircleAvatar(
                                            radius: 26,
                                            backgroundColor: Colors.white,
                                            child: widget.profileImage != null
                                                ? ClipOval(
                                                    child: Image.file(
                                                      widget.profileImage!,
                                                      width: 52,
                                                      height: 52,
                                                      fit: BoxFit.cover,
                                                    ),
                                                  )
                                                : Text(
                                                    _getInitials(userName ?? 'U'),
                                                    style: const TextStyle(
                                                      color: Color(0xFF7B2CBF),
                                                      fontSize: 20,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                          ),
                                          if (widget.onImagePick != null)
                                            Positioned(
                                              bottom: 0,
                                              right: 0,
                                              child: Container(
                                                padding: const EdgeInsets.all(5),
                                                decoration: const BoxDecoration(
                                                  color: Color(0xFF7B2CBF),
                                                  shape: BoxShape.circle,
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.black26,
                                                      blurRadius: 4,
                                                    ),
                                                  ],
                                                ),
                                                child: const Icon(
                                                  Icons.camera_alt,
                                                  size: 12,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),

                              Flexible(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.95),
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 20,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Text(
                                              "Status Hari Ini",
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.black54,
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: 0.3,
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: [
                                                    statusColor,
                                                    statusColor.withOpacity(0.8),
                                                  ],
                                                ),
                                                borderRadius: BorderRadius.circular(20),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: statusColor.withOpacity(0.3),
                                                    blurRadius: 8,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ],
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    _getStatusIcon(),
                                                    size: 14,
                                                    color: Colors.white,
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    statusHariIni,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.white,
                                                      letterSpacing: 0.3,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        
                                        const SizedBox(height: 14),
                                        
                                        Container(
                                          height: 1,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                Colors.transparent,
                                                Colors.grey.shade300,
                                                Colors.transparent,
                                              ],
                                            ),
                                          ),
                                        ),
                                        
                                        const SizedBox(height: 14),
                                        
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _buildTimeCard(
                                                icon: Icons.login_rounded,
                                                iconColor: const Color(0xFF4CAF50),
                                                label: "Masuk",
                                                time: jamMasuk,
                                                location: lokasiMasuk,
                                              ),
                                            ),
                                            
                                            Container(
                                              width: 1,
                                              height: 60,
                                              margin: const EdgeInsets.symmetric(horizontal: 12),
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                  colors: [
                                                    Colors.transparent,
                                                    Colors.grey.shade300,
                                                    Colors.transparent,
                                                  ],
                                                ),
                                              ),
                                            ),
                                            
                                            Expanded(
                                              child: _buildTimeCard(
                                                icon: Icons.logout_rounded,
                                                iconColor: const Color(0xFFFF5252),
                                                label: "Pulang",
                                                time: jamPulang,
                                                location: lokasiPulang,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String time,
    required String location,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.black54,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          time,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.location_on,
              size: 9,
              color: Colors.grey.shade400,
            ),
            const SizedBox(width: 2),
            Flexible(
              child: Text(
                location,
                style: TextStyle(
                  fontSize: 9,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ],
    );
  }

  IconData _getStatusIcon() {
    if (statusHariIni == "Sudah Pulang") return Icons.check_circle;
    if (statusHariIni == "Sedang Bekerja") return Icons.work;
    if (statusHariIni == "Belum Check-out") return Icons.access_time;
    return Icons.info;
  }

  static String _getDayName(int day) {
    const days = ["Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu", "Minggu"];
    return days[day - 1];
  }

  static String _getMonthName(int month) {
    const months = [
      "Januari","Februari","Maret","April","Mei","Juni",
      "Juli","Agustus","September","Oktober","November","Desember"
    ];
    return months[month - 1];
  }
}