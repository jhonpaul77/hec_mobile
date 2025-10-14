import 'package:flutter/material.dart';

class ProfileActionButtons extends StatelessWidget {
  final VoidCallback? onEditProfile;
  final VoidCallback? onChangePassword;
  final VoidCallback? onLogout;

  const ProfileActionButtons({
    super.key,
    this.onEditProfile,
    this.onChangePassword,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildButton(
          icon: Icons.edit_outlined,
          title: "Edit Profile",
          color: Colors.blue,
          onTap: onEditProfile,
        ),
        _buildButton(
          icon: Icons.lock_outline,
          title: "Change Password",
          color: Colors.orange,
          onTap: onChangePassword,
        ),
        _buildButton(
          icon: Icons.logout,
          title: "Logout",
          color: Colors.red,
          onTap: onLogout,
        ),
      ],
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String title,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
