import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hec_mobile/data/chat_detail_service.dart';
import 'package:hec_mobile/data/user_service.dart';

class ChatDetailPage extends StatefulWidget {
  final Map<String, dynamic> channel;

  const ChatDetailPage({super.key, required this.channel});

  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage> {
  final TextEditingController _messageController = TextEditingController();
  final ChatDetailService _chatService = ChatDetailService();
  final UserService _userService = UserService();

  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;
  String? _loginUsername;
  String? _partnerName; // ✅ TAMBAHAN: simpan partner_name
  int? _partnerId; // ✅ TAMBAHAN: simpan partner_id

  @override
  void initState() {
    super.initState();
    _initUserAndLoadMessages();
  }

  /// 🔹 Ambil data user login lalu muat pesan
  Future<void> _initUserAndLoadMessages() async {
    _loginUsername = await _userService.getLoginUsername();
    _partnerName = await _userService.getPartnerName(); // ✅ TAMBAHAN
    _partnerId = await _userService.getPartnerId(); // ✅ TAMBAHAN
    
    print("👤 Logged in as: $_loginUsername");
    print("👤 Partner Name: $_partnerName");
    print("👤 Partner ID: $_partnerId");
    
    await _loadMessages();
  }

  /// 🔹 Ambil isi pesan dari server berdasarkan channel_id
/// 🔹 Ambil isi pesan dari server berdasarkan channel_id
Future<void> _loadMessages() async {
  try {
    setState(() => _isLoading = true);
    
    // ✅ Kirim message_ids dari channel data
    final messageIds = widget.channel["message_ids"];
    print("📋 Channel has ${messageIds is List ? messageIds.length : 0} message_ids");
    
    final data = await _chatService.getMessagesByChannel(
      widget.channel["id"],
      messageIds is List ? messageIds : null // ✅ Pass message_ids
    );

    // 🧹 Filter hanya pesan valid (bukan sistem & tidak kosong)
    final filtered = data.where((msg) {
      final rawBody = (msg["body"] ?? "").toString();
      final body = cleanHtml(rawBody).toLowerCase();
      
      // Skip pesan kosong dan pesan sistem
      if (body.isEmpty) return false;
      if (body.contains("created") || 
          body.contains("updated") || 
          body.contains("deleted") ||
          body.contains("joined") ||
          body.contains("left")) {
        return false;
      }
      
      return true;
    }).toList();

    setState(() {
      _messages = filtered.reversed.toList();
      _isLoading = false;
    });
    
    print("✅ ${_messages.length} pesan valid dimuat");
  } catch (e) {
    setState(() => _isLoading = false);
    debugPrint("❌ Gagal memuat pesan: $e");
  }
}
  /// 🔹 Format tanggal jadi lebih enak dibaca
  String _formatDate(dynamic dt) {
    if (dt == null || dt == false) return "";
    try {
      return DateFormat("dd MMM yyyy, HH:mm", "id_ID")
          .format(DateTime.parse(dt.toString()).toLocal());
    } catch (_) {
      return "";
    }
  }

  /// 🔹 Amankan nilai dynamic agar tidak error tipe data
  String _safe(dynamic val) =>
      (val == null || val == false) ? '' : val.toString();

  /// 🔹 Bersihkan tag HTML dari teks (hapus <p>, <br>, dll)
  String cleanHtml(String html) {
    return html.replaceAll(RegExp(r'<[^>]*>'), '').trim();
  }

  /// ✅ PERBAIKAN: Cek apakah pesan dari user yang login
  bool _isCurrentUser(dynamic authorId) {
    if (authorId == null) return false;
    
    String authorName = "";
    
    // Handle format [id, "Nama"] dari Odoo
    if (authorId is List && authorId.length >= 2) {
      authorName = authorId[1].toString();
    } else {
      authorName = authorId.toString();
    }
    
    // Cek berdasarkan partner_name (lebih akurat)
    if (_partnerName != null && _partnerName!.isNotEmpty) {
      final match = authorName.toLowerCase().contains(_partnerName!.toLowerCase());
      print("🔍 Author: $authorName | Partner: $_partnerName | Match: $match");
      return match;
    }
    
    // Fallback ke loginUsername
    if (_loginUsername != null && _loginUsername!.isNotEmpty) {
      return authorName.toLowerCase().contains(_loginUsername!.toLowerCase());
    }
    
    return false;
  }

  /// 🔹 Kirim pesan ke server
  Future<void> _sendMessage() async {
    final msg = _messageController.text.trim();
    if (msg.isEmpty) return;

    setState(() => _isSending = true);

    try {
      await _chatService.sendMessage(widget.channel["id"], msg);
      _messageController.clear();
      
      // ✅ Tunggu sebentar sebelum refresh agar pesan sudah tersimpan di server
      await Future.delayed(const Duration(milliseconds: 500));
      await _loadMessages(); // refresh chat
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal mengirim pesan: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  /// ✅ PERBAIKAN: Ambil nama lawan bicara (untuk Direct Message)
  String _getDisplayName() {
    final channel = widget.channel;
    String displayName = _safe(channel["display_name"]);
    
    // Jika Direct Message, ambil nama lawan bicara
    if (channel["channel_type"] == "chat" && displayName.contains(",")) {
      final parts = displayName.split(",").map((e) => e.trim()).toList();
      
      // Cari nama yang bukan nama user login
      for (var name in parts) {
        if (_partnerName != null && 
            !name.toLowerCase().contains(_partnerName!.toLowerCase())) {
          return name;
        }
        if (_loginUsername != null && 
            !name.toLowerCase().contains(_loginUsername!.toLowerCase())) {
          return name;
        }
      }
    }
    
    return displayName.isNotEmpty ? displayName : _safe(channel["name"]);
  }

  @override
  Widget build(BuildContext context) {
    final channel = widget.channel;
    final name = _getDisplayName(); // ✅ Gunakan method baru
    final desc = _safe(channel["description"]);
    final members = channel["member_count"] ?? 0;
    final lastSeen = _formatDate(channel["last_interest_dt"]);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7B2CBF),
        foregroundColor: Colors.white,
        title: Text(name),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: "Info Channel",
            onPressed: () {
              _showChannelInfo(context, name, desc, members, lastSeen);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? const Center(
                        child: Text(
                          "Belum ada pesan di channel ini.",
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        reverse: true, // ✅ Pesan terbaru di bawah
                        padding: const EdgeInsets.all(12),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final msg = _messages[index];
                          final rawBody = _safe(msg["body"]);
                          final body = cleanHtml(rawBody);
                          final authorId = msg["author_id"];
                          
                          // Extract author name
                          final author = (authorId is List && authorId.length >= 2)
                              ? authorId[1].toString()
                              : _safe(authorId);
                          
                          final date = _formatDate(msg["date"]);
                          final isCurrentUser = _isCurrentUser(authorId); // ✅ Gunakan method baru

                          return Align(
                            alignment: isCurrentUser
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.of(context).size.width * 0.75,
                              ),
                              margin: const EdgeInsets.symmetric(vertical: 4.0),
                              padding: const EdgeInsets.all(12.0),
                              decoration: BoxDecoration(
                                color: isCurrentUser
                                    ? const Color(0xFF7B2CBF).withOpacity(0.85)
                                    : Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Tampilkan nama pengirim (kecuali pesan sendiri)
                                  if (!isCurrentUser)
                                    Text(
                                      author,
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  if (!isCurrentUser) const SizedBox(height: 4),
                                  
                                  // Isi pesan
                                  SelectableText(
                                    body.isNotEmpty ? body : "(pesan kosong)",
                                    style: TextStyle(
                                      color: isCurrentUser
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                  
                                  // Tanggal
                                  if (date.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: Text(
                                        date,
                                        style: TextStyle(
                                          color: isCurrentUser
                                              ? Colors.white70
                                              : Colors.grey.shade600,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  /// 🔹 Dialog info channel
  void _showChannelInfo(
    BuildContext context,
    String name,
    String desc,
    int members,
    String lastSeen,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("👥 Anggota: $members"),
            const SizedBox(height: 8),
            if (desc.isNotEmpty && desc != "false") Text("📝 $desc"),
            const SizedBox(height: 8),
            if (lastSeen.isNotEmpty) Text("🕒 Terakhir aktif: $lastSeen"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Tutup"),
          ),
        ],
      ),
    );
  }

  /// 🔹 Input pesan di bagian bawah
  Widget _buildMessageInput() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        color: Colors.white,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: "Ketik pesan...",
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                maxLines: null, // ✅ Bisa multiline
                textInputAction: TextInputAction.newline,
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _isSending ? null : _sendMessage,
              icon: Icon(
                Icons.send,
                color: _isSending ? Colors.grey : const Color(0xFF7B2CBF),
              ),
            ),
          ],
        ),
      ),
    );
  }
}