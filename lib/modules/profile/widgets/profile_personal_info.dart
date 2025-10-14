import 'package:flutter/material.dart';

class ProfilePersonalInfo extends StatelessWidget {
  final Map<String, dynamic>? userData;

  const ProfilePersonalInfo({super.key, required this.userData});

  Widget _infoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF7B2CBF)),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ),
          Expanded(
            flex: 5,
            child: Text(value, style: const TextStyle(color: Colors.black87, fontSize: 14)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String phone = userData?["work_phone"]?.toString() ?? "-";
    final String mobile = userData?["mobile"]?.toString() ?? "-";
    final String gender = userData?["gender"]?.toString() ?? "-";
    final String birthday = userData?["birthday"]?.toString() ?? "-";

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 6,
      shadowColor: Colors.black.withOpacity(0.08),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.person_outline, color: Color(0xFF7B2CBF)),
                const SizedBox(width: 8),
                const Text(
                  "Personal Information",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Container(height: 2, width: 40, color: const Color(0xFF7B2CBF)),
              ],
            ),
            const SizedBox(height: 10),
            _infoRow("Phone", phone, Icons.phone),
            _infoRow("Mobile", mobile, Icons.phone_android),
            _infoRow("Gender", gender, Icons.male),
            _infoRow("Birthday", birthday, Icons.cake),
          ],
        ),
      ),
    );
  }
}
