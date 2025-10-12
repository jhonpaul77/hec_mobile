import 'package:flutter/material.dart';

class HomeNotifications extends StatelessWidget {
  const HomeNotifications({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: const Icon(Icons.notifications, color: Colors.purple),
              title: Text("Notifikasi ${index + 1}",
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text("Detail notifikasi dari HR atau sistem.",
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
              trailing: const Icon(Icons.arrow_forward_ios,
                  size: 14, color: Colors.grey),
            ),
          ),
        ),
        childCount: 3,
      ),
    );
  }
}
