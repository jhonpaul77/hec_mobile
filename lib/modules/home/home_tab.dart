import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hec_mobile/data/user_service.dart'; // ✅ Path yang benar

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String? userName;
  String? userEmail;
  bool loading = true;
  File? _profileImage;

  // Dummy data absensi (bisa diganti dari API nanti)
  String? jamMasuk = "--:--";
  String? jamPulang = "--:--";
  String statusHariIni = "Belum Absen";

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final userService = UserService();
      
      // ✅ Ambil username dari SharedPreferences
      final username = await userService.getUsername();
      
      setState(() {
        userName = username ?? "User";
        userEmail = "$username@company.com"; // atau bisa ambil dari API
        loading = false;
      });
      
      print("✅ User loaded: $userName");
    } catch (e) {
      print("❌ Error ambil user: $e");
      setState(() {
        userName = "Guest";
        userEmail = "Tidak ada email";
        loading = false;
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _profileImage = File(picked.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentDate = DateTime.now();
    final formattedDate =
        "${_getDayName(currentDate.weekday)}, ${currentDate.day} ${_getMonthName(currentDate.month)} ${currentDate.year}";

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                // 🔹 Header
                SliverAppBar(
                  pinned: true,
                  expandedHeight: 250,
                  backgroundColor: const Color(0xFF6A1B9A),
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF8E24AA), Color(0xFF6A1B9A)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // 🔹 Kiri: Nama & Tanggal
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Hallo, ${userName ?? 'User'} 👋",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          formattedDate,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // 🔹 Kanan: Avatar dan Notifikasi
                                  Row(
                                    children: [
                                      // 🧑 Foto Profil
                                      Stack(
                                        children: [
                                          CircleAvatar(
                                            radius: 26,
                                            backgroundImage: _profileImage != null
                                                ? FileImage(_profileImage!)
                                                : const AssetImage("assets/images/avatar.png")
                                                    as ImageProvider,
                                          ),
                                          Positioned(
                                            bottom: 0,
                                            right: 0,
                                            child: GestureDetector(
                                              onTap: _pickImage,
                                              child: Container(
                                                padding: const EdgeInsets.all(4),
                                                decoration: const BoxDecoration(
                                                  color: Colors.white,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: const Icon(
                                                  Icons.camera_alt,
                                                  size: 14,
                                                  color: Colors.purple,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(width: 12),

                                      // 🔔 Ikon Notifikasi dengan Badge
                                      Stack(
                                        children: [
                                          IconButton(
                                            onPressed: () {
                                              print("🔔 Notifikasi diklik");
                                            },
                                            icon: const Icon(
                                              Icons.notifications,
                                              color: Colors.white,
                                              size: 28,
                                            ),
                                          ),
                                          Positioned(
                                            right: 8,
                                            top: 8,
                                            child: Container(
                                              padding: const EdgeInsets.all(4),
                                              decoration: const BoxDecoration(
                                                color: Colors.red,
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Text(
                                                "6",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),

                              // 🔹 Status Hari Ini
                              Card(
                                elevation: 4,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            "Status Hari Ini",
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            statusHariIni,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF6A1B9A),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Row(
                                            children: [
                                              const Icon(Icons.login,
                                                  color: Colors.green, size: 18),
                                              const SizedBox(width: 4),
                                              Text("Masuk: $jamMasuk",
                                                  style: const TextStyle(
                                                      fontSize: 13)),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              const Icon(Icons.logout,
                                                  color: Colors.red, size: 18),
                                              const SizedBox(width: 4),
                                              Text("Pulang: $jamPulang",
                                                  style: const TextStyle(
                                                      fontSize: 13)),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // 🔹 Menu Shortcut
                SliverToBoxAdapter(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildShortcut(Icons.login, "Absen Masuk", Colors.green),
                        _buildShortcut(Icons.logout, "Absen Pulang", Colors.red),
                        _buildShortcut(Icons.history, "Riwayat", Colors.blue),
                        _buildShortcut(Icons.calendar_month, "Cuti/Izin",
                            Colors.orange),
                      ],
                    ),
                  ),
                ),

                // 🔹 Grid Menu
                _buildSection("Menu Lainnya"),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2.4,
                    ),
                    delegate: SliverChildListDelegate([
                      _buildCardShortcut("Jadwal Kerja", "Shift Pagi",
                          Icons.schedule, Colors.purple),
                      _buildCardShortcut("Slip Gaji", "September 2025",
                          Icons.attach_money, Colors.teal),
                      _buildCardShortcut("Lembur", "2 Jam", Icons.timer,
                          Colors.deepOrange),
                      _buildCardShortcut("Profil", "Lihat Detail",
                          Icons.person, Colors.indigo),
                    ]),
                  ),
                ),

                // 🔹 Notifikasi
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                _buildSection("Notifikasi"),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: Card(
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.purple.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.notifications,
                                color: Colors.purple, size: 22),
                          ),
                          title: Text(
                            "Notifikasi ${index + 1}",
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 14),
                          ),
                          subtitle: const Text(
                            "Detail notifikasi dari HR atau sistem.",
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios,
                              size: 14, color: Colors.grey),
                        ),
                      ),
                    ),
                    childCount: 3,
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
    );
  }

  // 🔸 Widget Helpers
  Widget _buildShortcut(IconData icon, String title, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 8),
        Text(title,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }

  SliverToBoxAdapter _buildSection(String title) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.black87)),
      ),
    );
  }

  Widget _buildCardShortcut(
      String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 2),
                    Text(value,
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12)),
                  ]),
            ),
          ],
        ),
      ),
    );
  }

  // 🔸 Helper hari & bulan
  String _getDayName(int day) {
    const days = [
      "Senin",
      "Selasa",
      "Rabu",
      "Kamis",
      "Jumat",
      "Sabtu",
      "Minggu"
    ];
    return days[day - 1];
  }

  String _getMonthName(int month) {
    const months = [
      "Januari",
      "Februari",
      "Maret",
      "April",
      "Mei",
      "Juni",
      "Juli",
      "Agustus",
      "September",
      "Oktober",
      "November",
      "Desember"
    ];
    return months[month - 1];
  }
}