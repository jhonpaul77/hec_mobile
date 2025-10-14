import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ProfileHeader extends StatelessWidget {
  final Map<String, dynamic>? userData;
  final File? localImageFile;
  final bool isImageLoading;
  final Animation<double> fadeAnimation;
  final VoidCallback onImagePick;

  const ProfileHeader({
    super.key,
    required this.userData,
    required this.onImagePick,
    required this.fadeAnimation,
    this.localImageFile,
    this.isImageLoading = false,
  });

  ImageProvider? _decodeBase64Image(dynamic base64String) {
    try {
      if (base64String == null || base64String == "" || base64String == false) return null;
      String cleanBase64 = base64String.toString().replaceAll('\n', '').replaceAll('\r', '');
      while (cleanBase64.length % 4 != 0) cleanBase64 += '=';
      final bytes = base64Decode(cleanBase64);
      return MemoryImage(bytes);
    } catch (e) {
      debugPrint('⚠️ Gagal decode avatar_128: $e');
      return null;
    }
  }

  String _getInitials(String name) {
    if (name.trim().isEmpty) return "?";
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.length > 1
        ? (parts[0][0] + parts.last[0]).toUpperCase()
        : parts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final imageProvider = localImageFile != null
        ? FileImage(localImageFile!) as ImageProvider
        : _decodeBase64Image(userData?['avatar_128']);

    final name = (userData != null && userData!['name'] != null) ? userData!['name'].toString() : 'Tidak ada nama';
    final email = (userData != null && userData!['work_email'] != null) ? userData!['work_email'].toString() : '-';

    return SizedBox(
      height: 320,
      child: Stack(
        children: [
          // Gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF7B1FA2), Color(0xFF9B6FD6), Color(0xFFBA68C8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Decorative bubbles (subtle)
          Positioned(
            top: -50,
            right: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),
          Positioned(
            bottom: -30,
            left: -40,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),
          Positioned(
            top: 60,
            right: 40,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.04),
              ),
            ),
          ),

          // Content
          SafeArea(
            child: FadeTransition(
              opacity: fadeAnimation,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 6),

                    // Avatar (hero, tappable)
                    Hero(
                      tag: 'profile_avatar',
                      child: GestureDetector(
                        onTap: onImagePick,
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 18, offset: const Offset(0, 8)),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircleAvatar(
                                radius: 50, // 100px diameter
                                backgroundColor: Colors.white,
                                backgroundImage: imageProvider,
                                child: imageProvider == null
                                    ? Text(
                                        _getInitials(name),
                                        style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Color(0xFF7B2CBF)),
                                      )
                                    : null,
                              ),

                              // shimmer overlay when loading new image
                              if (isImageLoading)
                                Positioned.fill(
                                  child: Shimmer.fromColors(
                                    baseColor: Colors.white.withOpacity(0.6),
                                    highlightColor: Colors.white.withOpacity(0.95),
                                    child: Container(
                                      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.6)),
                                    ),
                                  ),
                                ),

                              // camera badge
                              Positioned(
                                bottom: 6,
                                right: 6,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF7B2CBF),
                                    shape: BoxShape.circle,
                                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6)],
                                  ),
                                  child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Name
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 8),

                    // Email pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.email_outlined, size: 14, color: Colors.white),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              email,
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
