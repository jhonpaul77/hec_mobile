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

class _ChatPageState extends State<ChatPage> with TickerProviderStateMixin {
  final ChatService _chatService = ChatService();
  final UserService _userService = UserService();

  List<Map<String, dynamic>> _directMessages = [];
  List<Map<String, dynamic>> _channels = [];
  bool _isLoading = true;
  String? _errorMessage;
  bool _hasNewMessage = false;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAllChats();
  }

  /// 🔹 Helper aman agar nilai tidak menyebabkan error
  String _safeString(dynamic val) {
    if (val == null || val == false) return "";
    return val.toString();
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

  /// 🔹 Ambil semua chat (direct + channel)
  Future<void> _loadAllChats() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final allChats = await _chatService.getAllChats();

      // 🔎 Pisahkan berdasarkan jenis channel
      final directMessages = allChats
          .where((c) => c["channel_type"] == "chat")
          .toList();
      final channels = allChats
          .where((c) =>
              c["channel_type"] != "chat" &&
              (c["channel_type"] == "channel" ||
               c["channel_type"] == "group"))
          .toList();

      // 🔁 Urutkan berdasarkan last_interest_dt terbaru
      directMessages.sort((a, b) => _compareDate(b, a));
      channels.sort((a, b) => _compareDate(b, a));

      setState(() {
        _directMessages = directMessages;
        _channels = channels;
        _isLoading = false;
      });

      // 🔔 Jika ada pesan baru dari server, tandai untuk notifikasi
      if (mounted) {
        _hasNewMessage = true;
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  /// 🔹 Bantu urutkan tanggal (descending)
  int _compareDate(Map<String, dynamic> a, Map<String, dynamic> b) {
  final ad = _safeString(a["last_interest_dt"]);
  final bd = _safeString(b["last_interest_dt"]);

  if (ad.isEmpty && bd.isEmpty) return 0;
  if (ad.isEmpty) return 1;
  if (bd.isEmpty) return -1;

  try {
    return DateTime.parse(ad).compareTo(DateTime.parse(bd));
  } catch (_) {
    return 0;
  }
}

  /// 🔹 Bangun daftar tampilan chat list
  Widget _buildChatList(List<Map<String, dynamic>> chats) {
    if (chats.isEmpty) {
      return const Center(
        child: Text(
          "Belum ada percakapan.",
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: chats.length,
      itemBuilder: (context, index) {
        final chat = chats[index];
        final name = _safeString(
          chat["display_name"] ?? chat["name"] ?? "Tanpa Nama",
        );
        final desc = _safeString(chat["description"]);
        final last = _formatTime(_safeString(chat["last_interest_dt"]));
        final members = chat["member_count"] ?? 1;

        return ListTile(
          leading: Stack(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFF7B2CBF),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : "?",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              if (_hasNewMessage && index == 0)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          title: Text(
            name,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          subtitle: Text(
            desc.isNotEmpty ? desc : "Tidak ada deskripsi",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                last,
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "$members anggota",
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatDetailPage(channel: chat),
              ),
            );
            setState(() => _hasNewMessage = false); // hilangkan notif setelah dibuka
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7B2CBF),
        foregroundColor: Colors.white,
        title: const Text(
          "Messages",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _loadAllChats,
            icon: const Icon(Icons.refresh),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.chat_bubble_outline, size: 18),
                  const SizedBox(width: 6),
                  const Text("Direct"),
                  if (_hasNewMessage)
                    const Padding(
                      padding: EdgeInsets.only(left: 6.0),
                      child: Icon(Icons.circle, color: Colors.red, size: 8),
                    ),
                ],
              ),
            ),
            const Tab(
              icon: Icon(Icons.groups_outlined, size: 18),
              text: "Channels",
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF7B2CBF)),
            )
          : _errorMessage != null
              ? Center(
                  child: Text(
                    "❌ $_errorMessage",
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    RefreshIndicator(
                      onRefresh: _loadAllChats,
                      child: _buildChatList(_directMessages),
                    ),
                    RefreshIndicator(
                      onRefresh: _loadAllChats,
                      child: _buildChatList(_channels),
                    ),
                  ],
                ),
    );
  }
}
