import 'package:flutter/material.dart';

class ProfileWorkInfo extends StatelessWidget {
  final Map<String, dynamic>? userData;

  const ProfileWorkInfo({super.key, required this.userData});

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
    // Cek company
    String companyName = "-";
    if (userData?["company_id"] != null && userData?["company_id"] != false) {
      if (userData!["company_id"] is List && userData!["company_id"].length > 1) {
        companyName = userData!["company_id"][1];
      } else {
        companyName = userData!["company_id"].toString();
      }
    }

    // Cek department
    String department = "-";
    if (userData?["department_id"] != null && userData?["department_id"] != false) {
      if (userData!["department_id"] is List && userData!["department_id"].length > 1) {
        department = userData!["department_id"][1];
      } else {
        department = userData!["department_id"].toString();
      }
    }

    // Cek work location
    String workLocation = "-";
    if (userData?["work_location_id"] != null && userData?["work_location_id"] != false) {
      if (userData!["work_location_id"] is List && userData!["work_location_id"].length > 1) {
        workLocation = userData!["work_location_id"][1];
      } else {
        workLocation = userData!["work_location_id"].toString();
      }
    }

    final String jobTitle = userData?["job_title"]?.toString() ?? "-";
    final String workEmail = userData?["work_email"]?.toString() ?? "-";
    final String workPhone = userData?["work_phone"]?.toString() ?? "-";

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
                const Icon(Icons.business_center_outlined, color: Color(0xFF7B2CBF)),
                const SizedBox(width: 8),
                const Text(
                  "Work Information",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Container(height: 2, width: 40, color: Color(0xFF7B2CBF)),
              ],
            ),
            const SizedBox(height: 10),
            _infoRow("Company", companyName, Icons.business),
            _infoRow("Department", department, Icons.account_tree),
            _infoRow("Job Title", jobTitle, Icons.work_outline),
            _infoRow("Work Email", workEmail, Icons.email_outlined),
            _infoRow("Work Phone", workPhone, Icons.phone),
            _infoRow("Work Location", workLocation, Icons.location_on_outlined),
          ],
        ),
      ),
    );
  }
}
