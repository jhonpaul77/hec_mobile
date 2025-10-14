import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

import 'widgets/profile_header.dart';
import 'widgets/profile_personal_info.dart';
import 'widgets/profile_work_info.dart';
import 'widgets/profile_action_buttons.dart';

import 'package:hec_mobile/data/profile_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> with SingleTickerProviderStateMixin {
  Map<String, dynamic>? userData;
  bool loading = true;
  String? error;

  File? _localImageFile;
  bool _imageLoading = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  static const String _kLocalImageKey = 'local_profile_image_path';

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _animController.forward();

    _loadLocalImage();
    _loadProfile();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final data = await ProfileService().getProfileData();
      if (!mounted) return;
      setState(() {
        userData = data["records"] != null && data["records"].isNotEmpty ? data["records"][0] : data;
        loading = false;
      });
      debugPrint('✅ Profil berhasil dimuat: $userData');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
        loading = false;
      });
      debugPrint('❌ Error loading profile: $e');
    }
  }

  Future<void> _loadLocalImage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final path = prefs.getString(_kLocalImageKey);
      if (path != null && path.isNotEmpty) {
        final file = File(path);
        if (await file.exists()) {
          setState(() {
            _localImageFile = file;
          });
        } else {
          await prefs.remove(_kLocalImageKey);
        }
      }
    } catch (e) {
      debugPrint('⚠️ Gagal load local image: $e');
    }
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (picked == null) return;

      setState(() => _imageLoading = true);

      final bytes = await picked.readAsBytes();
      final dir = await getApplicationDocumentsDirectory();
      final fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedFile = File('${dir.path}/$fileName');
      await savedFile.writeAsBytes(bytes, flush: true);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kLocalImageKey, savedFile.path);

      if (!mounted) return;
      setState(() {
        _localImageFile = savedFile;
        _imageLoading = false;
      });

      debugPrint('✅ Profile image saved local: ${savedFile.path}');
    } catch (e) {
      if (mounted) setState(() => _imageLoading = false);
      debugPrint('❌ Error pick/save image: $e');
    }
  }

  void _onEditProfile() {
    // placeholder: navigate to edit profile
    // Navigator.of(context).pushNamed('/profile/edit', arguments: userData);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Edit Profile tapped')));
  }

  void _onChangePassword() {
    // placeholder: navigate to change password
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Change Password tapped')));
  }

  void _onLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Yakin ingin keluar dari akun?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Logout')),
        ],
      ),
    );
    if (confirmed == true) {
      // lakukan proses logout (bersihkan token, navigasi ke login, dsb.)
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logged out')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Modern Scroll Soft: header + slightly overlapping cards with soft spacing
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: SafeArea(
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : error != null
                ? _buildErrorView()
                : CustomScrollView(
                    slivers: [
                      // Header (full, with gradient + bubbles)
                      SliverToBoxAdapter(
                        child: ProfileHeader(
                          userData: userData,
                          localImageFile: _localImageFile,
                          isImageLoading: _imageLoading,
                          fadeAnimation: _fadeAnim,
                          onImagePick: _pickImage,
                        ),
                      ),

                      // Content (cards) - overlap a bit to create modern effect
                      SliverToBoxAdapter(
                        child: Transform.translate(
                          offset: const Offset(0, -24),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Personal info
                                ProfilePersonalInfo(userData: userData),
                                const SizedBox(height: 12),

                                // Work info
                                ProfileWorkInfo(userData: userData),
                                const SizedBox(height: 16),

                                // Action buttons card container (white background)
                                Card(
                                  margin: const EdgeInsets.symmetric(vertical: 8),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  elevation: 4,
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: ProfileActionButtons(
                                      onEditProfile: _onEditProfile,
                                      onChangePassword: _onChangePassword,
                                      onLogout: _onLogout,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 40),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle),
              child: Icon(Icons.error_outline, size: 64, color: Colors.red.shade400),
            ),
            const SizedBox(height: 24),
            Text(
              "Gagal Memuat Profil",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey.shade800),
            ),
            const SizedBox(height: 8),
            Text(
              error ?? '-',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  loading = true;
                  error = null;
                });
                _loadProfile();
              },
              icon: const Icon(Icons.refresh),
              label: const Text("Coba Lagi"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7B2CBF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
