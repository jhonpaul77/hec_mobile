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

  @override
  void initState() {
    super.initState();
    _initUserAndLoadMessages();
  }

  /// 🔹 Ambil username login lalu muat pesan
  Future<void> _initUserAndLoadMessages() async {
    _loginUsername = await _userService.getLoginUsername();
    await _loadMessages();
  }

  /// 🔹 Ambil isi pesan dari server berdasarkan channel_id
  Future<void> _loadMessages() async {
    try {
      setState(() => _isLoading = true);
      final data = await _chatService.getMessagesByChannel(widget.channel["id"]);

      // 🧹 Filter hanya pesan valid (bukan sistem & tidak kosong)
      final filtered = data.where((msg) {
        final rawBody = (msg["body"] ?? "").toString();
        final body = cleanHtml(rawBody).toLowerCase();
        return body.isNotEmpty &&
            !(body.contains("created") ||
              body.contains("updated") ||
              body.contains("deleted"));
      }).toList();

      setState(() {
        _messages = filtered.reversed.toList();
        _isLoading = false;
      });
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

  /// 🔹 Kirim pesan ke server
  Future<void> _sendMessage() async {
    final msg = _messageController.text.trim();
    if (msg.isEmpty) return;

    setState(() => _isSending = true);

    try {
      await _chatService.sendMessage(widget.channel["id"], msg);
      _messageController.clear();
      await _loadMessages(); // refresh chat
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal mengirim pesan: $e")),
      );
    } finally {
      setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final channel = widget.channel;
    final name = _safe(channel["display_name"]).isNotEmpty
        ? _safe(channel["display_name"])
        : _safe(channel["name"]);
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
                        padding: const EdgeInsets.all(12),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final msg = _messages[index];
                          final rawBody = _safe(msg["body"]);
                          final body = cleanHtml(rawBody);
                          final author = (msg["author_id"] is List)
                              ? msg["author_id"][1]
                              : _safe(msg["author_id"]);
                          final date = _formatDate(msg["date"]);

                          final isCurrentUser = _loginUsername != null &&
                              author
                                  .toString()
                                  .toLowerCase()
                                  .contains(_loginUsername!.toLowerCase());

                          final isSystemMessage = body.toLowerCase().contains("created") ||
                              body.toLowerCase().contains("updated") ||
                              body.toLowerCase().contains("deleted");

                          return Align(
                            alignment: isSystemMessage
                                ? Alignment.center
                                : (isCurrentUser
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft),
                            child: Container(
                              margin:
                                  const EdgeInsets.symmetric(vertical: 4.0),
                              padding: const EdgeInsets.all(12.0),
                              decoration: BoxDecoration(
                                color: isSystemMessage
                                    ? Colors.grey.shade200
                                    : (isCurrentUser
                                        ? const Color(0xFF7B2CBF)
                                            .withOpacity(0.85)
                                        : Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (!isSystemMessage)
                                    Text(
                                      author,
                                      style: TextStyle(
                                        color: isCurrentUser
                                            ? Colors.white70
                                            : Colors.grey.shade700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  if (!isSystemMessage)
                                    const SizedBox(height: 4),
                                  SelectableText(
                                    body.isNotEmpty ? body : "(pesan kosong)",
                                    style: TextStyle(
                                      color: isSystemMessage
                                          ? Colors.grey.shade600
                                          : (isCurrentUser
                                              ? Colors.white
                                              : Colors.black87),
                                      fontStyle: isSystemMessage
                                          ? FontStyle.italic
                                          : FontStyle.normal,
                                    ),
                                  ),
                                  if (date.isNotEmpty)
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(top: 4.0),
                                      child: Text(
                                        date,
                                        style: TextStyle(
                                          color: isSystemMessage
                                              ? Colors.grey.shade500
                                              : (isCurrentUser
                                                  ? Colors.white70
                                                  : Colors.grey.shade600),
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
            if (desc.isNotEmpty) Text("📝 $desc"),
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
