import 'package:flutter/material.dart';

// 🔹 Import bagian modular
import 'home_header.dart';
import 'home_shortcuts.dart';
import 'home_menu.dart';
import 'home_notifications.dart';

class HomeTab extends StatefulWidget {
  final Function(VoidCallback)? onRefreshCallbackSet; // ✅ callback untuk register refresh ke parent

  const HomeTab({
    super.key,
    this.onRefreshCallbackSet,
  });

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  bool loading = false;

  @override
  void initState() {
    super.initState();

    // 🔹 Daftarkan fungsi refresh ke parent (HomePage)
    widget.onRefreshCallbackSet?.call(_refreshData);

    // 🔹 Muat data pertama kali (bisa isi _loadUser(), _loadAttendanceData() dll)
    _initializeData();
  }

  Future<void> _initializeData() async {
    setState(() => loading = true);

    // TODO: Panggil fungsi async seperti load user/absensi di sini
    await Future.delayed(const Duration(milliseconds: 500)); // simulasi loading

    setState(() => loading = false);
  }

  /// 🔄 Fungsi yang dipanggil saat parent (HomePage) trigger refresh
  Future<void> _refreshData() async {
    print("🔄 HomeTab: Refreshing data...");
    await _initializeData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refreshData,
              child: CustomScrollView(
                slivers: const [
                  // 🔹 Bagian atas: Halo user + status absensi
                  HomeHeader(),

                  // 🔹 Menu cepat: Absen Masuk - Pulang - Riwayat - Cuti/Izin
                  HomeShortcuts(),

                  // 🔹 Section judul "Menu Lainnya"
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Text(
                        "Menu Lainnya",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),

                  // 🔹 Menu lainnya (grid)
                  HomeMenu(),

                  // 🔹 Section judul "Notifikasi"
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Text(
                        "Notifikasi",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),

                  // 🔹 Daftar notifikasi
                  HomeNotifications(),

                  SliverToBoxAdapter(child: SizedBox(height: 80)),
                ],
              ),
            ),
    );
  }
}
