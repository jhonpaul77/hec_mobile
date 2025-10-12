import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hec_mobile/data/chat_service.dart';
import 'package:hec_mobile/data/user_service.dart';
import 'chat_detail_page.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final ChatService _chatService = ChatService();
  final UserService _userService = UserService();

  List<Map<String, dynamic>> _channels = [];
  bool _isLoading = true;
  String? _errorMessage;
  String? _loginUsername;

  @override
  void initState() {
    super.initState();
    _initUserAndLoadDM();
  }

  /// 🔹 Ambil username login lalu load DM
  Future<void> _initUserAndLoadDM() async {
    _loginUsername = await _userService.getLoginUsername();
    await _loadDirectMessages();
  }

  /// 🔹 Helper aman agar nilai tidak menyebabkan error
  String _safe(dynamic val) =>
      (val == null || val == false) ? '' : val.toString();

  /// 🔹 Ambil direct messages dari Odoo (channel_type = chat)
  Future<void> _loadDirectMessages() async {
    try {
      setState(() => _isLoading = true);
      final data = await _chatService.getDirectMessages();

      // (opsional) filter hanya yang ada nama user login di nama channel
      final filtered = data.where((ch) {
        final name = _safe(ch["display_name"]).toLowerCase();
        return _loginUsername != null &&
            name.contains(_loginUsername!.toLowerCase()) == false;
      }).toList();

      setState(() {
        _channels = filtered;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  /// 🔹 Format tanggal agar rapi
  String _formatTime(String? dateString) {
    if (dateString == null) return "";
    try {
      final dt = DateTime.parse(dateString).toLocal();
      return DateFormat("dd MMM yyyy, HH:mm", "id_ID").format(dt);
    } catch (_) {
      return "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7B2CBF),
        foregroundColor: Colors.white,
        title: const Text(
          "Direct Messages",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _loadDirectMessages,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF7B2CBF)),
            )
          : _errorMessage != null
              ? Center(child: Text("❌ $_errorMessage"))
              : RefreshIndicator(
                  onRefresh: _loadDirectMessages,
                  child: _channels.isEmpty
                      ? const Center(
                          child: Text(
                            "Tidak ada direct message untuk akun Anda.",
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _channels.length,
                          itemBuilder: (context, index) {
                            final chat = _channels[index];
                            final name = _safe(chat["display_name"]);
                            final desc = _safe(chat["description"]);
                            final last = _formatTime(_safe(chat["last_interest_dt"]));
                            final members = chat["member_count"] ?? 1;

                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFF7B2CBF),
                                child: Text(
                                  name.isNotEmpty ? name[0].toUpperCase() : "?",
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                              title: Text(
                                name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              subtitle: Text(
                                desc.isNotEmpty
                                    ? desc
                                    : "$members anggota",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                ),
                              ),
                              trailing: Text(
                                last,
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 11,
                                ),
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ChatDetailPage(channel: chat),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
    );
  }
}
