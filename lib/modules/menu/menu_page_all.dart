import 'package:flutter/material.dart';
import 'package:hec_mobile/data/menu_service_all.dart';

class MenuPageAll extends StatefulWidget {
  const MenuPageAll({super.key});

  @override
  State<MenuPageAll> createState() => _MenuPageAllState();
}

class _MenuPageAllState extends State<MenuPageAll> {
  late Future<List<MenuItem>> _menusFuture;

  @override
  void initState() {
    super.initState();
    _menusFuture = MenuService().fetchAllMenus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("All Menus"),
        backgroundColor: Colors.deepPurple,
      ),
      body: FutureBuilder<List<MenuItem>>(
        future: _menusFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('❌ Error: ${snapshot.error}'));
          }

          final menus = snapshot.data ?? [];

          if (menus.isEmpty) {
            return const Center(child: Text("Tidak ada menu tersedia"));
          }

          // 🔹 Ganti dari GridView ke ListView karena tanpa iconBase64
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: menus.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final menu = menus[index];
              return ListTile(
                leading: const Icon(Icons.menu, color: Colors.deepPurple),
                title: Text(
                  menu.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  "ID: ${menu.id} • Active: ${menu.active ? 'Yes' : 'No'}",
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("📂 Opened ${menu.name}")),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
