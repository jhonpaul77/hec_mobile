import 'package:flutter/material.dart';
import 'package:hec_mobile/modules/home/user_service.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String? userName;
  String? userEmail;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final userService = UserService();
      final user = await userService.fetchUserProfile();
      if (user != null) {
        setState(() {
          userName = user.name;
          userEmail = user.email;
          loading = false;
        });
      }
    } catch (e) {
      print("❌ Error ambil user: $e");
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: CustomScrollView(
        slivers: [
          // 🔹 SliverAppBar dengan collapse/expand
          SliverAppBar(
            pinned: true,
            expandedHeight: 220,
            backgroundColor: Colors.purple,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF9C27B0), Color(0xFF673AB7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                padding: const EdgeInsets.only(
                    top: 50, left: 16, right: 16, bottom: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Greeting & Avatar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loading
                                  ? "Hallo..."
                                  : "Hallo, ${userName ?? 'User'} 👋",
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 16),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              loading
                                  ? "Memuat data..."
                                  : (userEmail ?? 'Tanpa email'),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const CircleAvatar(
                          radius: 22,
                          backgroundImage:
                              AssetImage("assets/images/avatar.png"),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Main Pocket Card
                    Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 4,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        width: double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Main Pocket",
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: const [
                                Text("Rp0",
                                    style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold)),
                                Icon(Icons.visibility_off),
                              ],
                            ),
                            const SizedBox(height: 5),
                            const Text("5050 3417 4108",
                                style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 🔹 Shortcut Menu
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildShortcut(Icons.send, "Transfer & Pay", Colors.purple),
                  _buildShortcut(Icons.qr_code, "Scan QRIS", Colors.orange),
                  _buildShortcut(
                      Icons.account_balance_wallet, "My Wallet", Colors.green),
                  _buildShortcut(Icons.trending_up, "Invest", Colors.red),
                ],
              ),
            ),
          ),

          // 🔹 Section: Plan Ahead
          SliverToBoxAdapter(child: _buildSection("Plan Ahead", action: "Show")),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                shape:
                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: const Icon(Icons.add_circle, color: Colors.purple),
                  title: const Text("Create Payment Plan"),
                  onTap: () {},
                ),
              ),
            ),
          ),

          // 🔹 Section: Shortcuts
          SliverToBoxAdapter(child: _buildSection("Shortcuts", action: "Edit")),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid.count(
              crossAxisCount: 2,
              childAspectRatio: 2.8,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _buildCardShortcut(
                    "Main Pocket", "Rp0", Icons.savings, Colors.green),
                _buildCardShortcut("My Balance", "Rp17.715",
                    Icons.account_balance_wallet, Colors.orange),
                _buildCardShortcut(
                    "Investment", "New", Icons.trending_up, Colors.red),
                _buildCardShortcut(
                    "Auto-Budgeting", "New", Icons.settings, Colors.blue),
              ],
            ),
          ),

          // 🔹 Dummy Notification List
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return ListTile(
                  leading: const Icon(Icons.notifications),
                  title: Text("Notifikasi ke-${index + 1}"),
                  subtitle: const Text("Detail notifikasi"),
                );
              },
              childCount: 10,
            ),
          ),
        ],
      ),
    );
  }

  // 🔹 Helper Widgets
  Widget _buildShortcut(IconData icon, String title, Color color) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildSection(String title, {String? action}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          if (action != null)
            Text(action,
                style: const TextStyle(
                    color: Colors.purple, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildCardShortcut(
      String title, String value, IconData icon, Color color) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(value, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
