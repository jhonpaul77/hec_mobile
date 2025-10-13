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
  String? _loginUsername;
  int? _userId;
  int? _partnerId; // ✅ TAMBAHAN: simpan partner_id

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initUserAndLoadChats();
  }

  Future<void> _initUserAndLoadChats() async {
    _loginUsername = await _userService.getLoginUsername();
    _userId = await _userService.getUserId();
    _partnerId = await _userService.getPartnerId(); // ✅ TAMBAHAN: ambil partner_id
    
    print("🆔 User ID loaded: $_userId (type: ${_userId.runtimeType})");
    print("👤 Partner ID loaded: $_partnerId (type: ${_partnerId.runtimeType})");
    
    await _loadAllChats();
  }

  String _safe(dynamic val) => (val == null || val == false) ? '' : val.toString();

  String _formatTime(String? dateString) {
    if (dateString == null) return "";
    try {
      final dt = DateTime.parse(dateString).toLocal();
      return DateFormat("dd MMM yyyy, HH:mm", "id_ID").format(dt);
    } catch (_) {
      return "";
    }
  }

  // ✅ PERBAIKAN: Cek berdasarkan partner_id
  bool _isUserMember(Map<String, dynamic> chat) {
    if (_partnerId == null) {
      print("⚠️ partnerId is null");
      return false;
    }

    final partners = chat["channel_partner_ids"]; // ✅ GANTI ke partner_ids
    final chatName = chat["display_name"] ?? "Unknown";
    
    print("🔍 Checking membership for: $chatName");
    print("   Partner ID: $_partnerId (${_partnerId.runtimeType})");
    print("   Partners: $partners (${partners.runtimeType})");

    if (partners == null) {
      print("   ❌ Partners is null");
      return false;
    }

    if (partners is List) {
      print("   📋 Partners list: $partners");
      
      for (var i = 0; i < partners.length; i++) {
        final p = partners[i];
        print("      [$i] = $p (${p.runtimeType})");
        
        // Case 1: Direct integer comparison
        if (p is int && p == _partnerId) {
          print("   ✅ Match found (int): $p == $_partnerId");
          return true;
        }
        
        // Case 2: List format [id, name]
        if (p is List && p.isNotEmpty) {
          final partnerIdInList = p[0];
          print("      -> Nested ID: $partnerIdInList (${partnerIdInList.runtimeType})");
          if (partnerIdInList == _partnerId) {
            print("   ✅ Match found (list): $partnerIdInList == $_partnerId");
            return true;
          }
        }
      }
      
      print("   ❌ No match found");
      return false;
    }

    print("   ❌ Partners is not a List");
    return false;
  }

  Future<void> _loadAllChats() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final allChats = await _chatService.getAllChats();
      print("📦 Total chats fetched: ${allChats.length}");
      print("═══════════════════════════════════════");

      // Filter Direct Messages
      final directMessages = allChats.where((c) {
        final isChat = c["channel_type"] == "chat";
        if (!isChat) return false;
        
        print("\n💬 Processing DM: ${c['display_name']}");
        final isMember = _isUserMember(c);
        print("   Result: ${isMember ? '✅ INCLUDED' : '❌ EXCLUDED'}");
        
        return isMember;
      }).toList();

      print("\n═══════════════════════════════════════");

      // Filter Channels
      final channels = allChats.where((c) {
        final isChannel = c["channel_type"] == "channel" || c["channel_type"] == "group";
        if (!isChannel) return false;
        
        print("\n📢 Processing Channel: ${c['display_name']}");
        final isMember = _isUserMember(c);
        print("   Result: ${isMember ? '✅ INCLUDED' : '❌ EXCLUDED'}");
        
        return isMember;
      }).toList();

      print("\n═══════════════════════════════════════");

      directMessages.sort((a, b) => _compareDate(b, a));
      channels.sort((a, b) => _compareDate(b, a));

      setState(() {
        _directMessages = directMessages;
        _channels = channels;
        _isLoading = false;
      });

      print("✅ FINAL RESULTS:");
      print("   Direct Messages: ${_directMessages.length}");
      print("   Channels: ${_channels.length}");

      _hasNewMessage = true;
    } catch (e) {
      print("❌ Error loading chats: $e");
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  int _compareDate(Map<String, dynamic> a, Map<String, dynamic> b) {
    final ad = _safe(a["last_interest_dt"]);
    final bd = _safe(b["last_interest_dt"]);

    if (ad.isEmpty && bd.isEmpty) return 0;
    if (ad.isEmpty) return 1;
    if (bd.isEmpty) return -1;

    try {
      return DateTime.parse(ad).compareTo(DateTime.parse(bd));
    } catch (_) {
      return 0;
    }
  }

  /// 🧠 Ambil nama lawan bicara (bukan user login)
  String _getPartnerName(Map<String, dynamic> chat) {
    String displayName = _safe(chat["display_name"]);

    if (chat["channel_type"] == "chat" && displayName.contains(",")) {
      final parts = displayName.split(",").map((e) => e.trim()).toList();
      for (var name in parts) {
        if (_loginUsername == null) continue;
        if (!name.toLowerCase().contains(_loginUsername!.toLowerCase())) {
          return name;
        }
      }
    }

    return displayName;
  }

  Widget _buildChatList(List<Map<String, dynamic>> chats, {bool isDirect = false}) {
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
        final name = isDirect ? _getPartnerName(chat) : _safe(chat["display_name"]);
        final desc = _safe(chat["description"]);
        final last = _formatTime(_safe(chat["last_interest_dt"]));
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
                const Positioned(
                  right: 0,
                  top: 0,
                  child: CircleAvatar(radius: 5, backgroundColor: Colors.red),
                ),
            ],
          ),
          title: Text(
            name,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            desc.isNotEmpty ? desc : "Tidak ada deskripsi",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          trailing: Text(
            last,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatDetailPage(channel: chat),
              ),
            );
            setState(() => _hasNewMessage = false);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FE),
        appBar: AppBar(
          backgroundColor: const Color(0xFF7B2CBF),
          foregroundColor: Colors.white,
          title: const Text("Messages", style: TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            IconButton(onPressed: _loadAllChats, icon: const Icon(Icons.refresh)),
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
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF7B2CBF)))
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
                        child: _buildChatList(_directMessages, isDirect: true),
                      ),
                      RefreshIndicator(
                        onRefresh: _loadAllChats,
                        child: _buildChatList(_channels),
                      ),
                    ],
                  ),
      ),
    );
  }
}