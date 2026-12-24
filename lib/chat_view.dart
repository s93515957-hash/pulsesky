import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:ui';

class ChatView extends StatefulWidget {
  final String currentUserId;
  final String currentUserName;

  const ChatView({
    super.key,
    this.currentUserId = 'satyam_pulse_01',
    this.currentUserName = 'Satyam',
  });

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  bool _isDarkMode = true;
  String? _selectedPeerId;
  String? _selectedPeerName;
  final TextEditingController _msgController = TextEditingController();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Dual-tone colors (Built-in to avoid missing theme.dart errors)
  Color get _bg => _isDarkMode ? const Color(0xFF0A0E17) : const Color(0xFFF2F5FA);
  Color get _card => _isDarkMode
      ? Colors.white.withOpacity(0.08)
      : Colors.white.withOpacity(0.75);
  Color get _border => _isDarkMode
      ? Colors.white.withOpacity(0.14)
      : Colors.black.withOpacity(0.08);
  Color get _text => _isDarkMode ? Colors.white : const Color(0xFF0F172A);
  Color get _subText => _isDarkMode ? Colors.white60 : Colors.black54;
  Color get _accent => const Color(0xFF00E5FF);

  // Sample stories list (Instagram style)
  final List _stories = [
    {'name': 'Your Story', 'id': 'mrscrown_15', 'emoji': '🏃'},
    {'name': 'Aarav', 'id': 'aarav_02', 'emoji': '🔥'},
    {'name': 'Riya', 'id': 'satyam.00258', 'emoji': '🎧'},
    {'name': 'Kabir', 'id': 'kabir_04', 'emoji': '⚡'},
  ];

  String _chatRoomId(String a, String b) {
    final ids = [a, b]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  Future<void> _sendMessage() async {
    final text = _msgController.text.trim();
    if (text.isEmpty || _selectedPeerId == null) return;
    _msgController.clear();

    final roomId = _chatRoomId(widget.currentUserId, _selectedPeerId!);
    try {
      await _db.collection('chats').doc(roomId).collection('messages').add({
        'senderId': widget.currentUserId,
        'text': text,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Firestore Error: $e')),
        );
      }
    }
  }

  void _showQrPairingDialog() {
    showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: AlertDialog(
          backgroundColor: _isDarkMode ? const Color(0xFF141B2D) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: _border),
          ),
          title: Text(
            'PulseSky QR Pair',
            style: TextStyle(color: _text, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: QrImageView(
                  data: 'pulsesky://pair/${widget.currentUserId}',
                  version: QrVersions.auto,
                  size: 180.0,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'ID: ${widget.currentUserId}',
                style: TextStyle(color: _subText, fontSize: 13),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close', style: TextStyle(color: _accent)),
            ),
          ],
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    // Pure iOS OLED Colors Override
    final iosBg = _isDarkMode ? const Color(0xFF000000) : const Color(0xFFF2F2F7);
    final iosCard = _isDarkMode ? const Color(0xFF1C1C1E) : Colors.white;
    final iosBlue = const Color(0xFF0A84FF);
    final iosBorder = _isDarkMode
        ? Colors.white.withOpacity(0.12)
        : Colors.black.withOpacity(0.08);
    final iosText = _isDarkMode ? Colors.white : Colors.black;
    final iosSubText = _isDarkMode ? const Color(0xFF8E8E93) : const Color(0xFF6C6C70);

    return Scaffold(
      backgroundColor: iosBg,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
            child: AppBar(
              backgroundColor: iosBg.withOpacity(0.65),
              elevation: 0,
              scrolledUnderElevation: 0,
              leading: _selectedPeerId != null
                  ? IconButton(
                      icon: Icon(Icons.chevron_left_rounded, color: iosBlue, size: 32),
                      onPressed: () => setState(() {
                        _selectedPeerId = null;
                        _selectedPeerName = null;
                      }),
                    )
                  : null,
              title: Text(
                _selectedPeerName ?? 'Messages',
                style: TextStyle(
                  color: iosText,
                  fontSize: _selectedPeerId == null ? 24 : 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              actions: [
                IconButton(
                  icon: Icon(Icons.qr_code_2_rounded, color: iosBlue, size: 24),
                  onPressed: _showQrPairingDialog,
                ),
                IconButton(
                  icon: Icon(
                    _isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    color: iosBlue,
                    size: 22,
                  ),
                  onPressed: () => setState(() => _isDarkMode = !_isDarkMode),
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
      ),
      body: _selectedPeerId == null
          ? _buildInboxView(iosBg, iosCard, iosBlue, iosBorder, iosText, iosSubText)
          : _buildChatRoomView(iosBg, iosCard, iosBlue, iosBorder, iosText, iosSubText),
    );
  }

  Widget _buildInboxView(
    Color iosBg,
    Color iosCard,
    Color iosBlue,
    Color iosBorder,
    Color iosText,
    Color iosSubText,
  ) {
    final peers = [
      {'id': 'aarav_02', 'name': 'Aarav', 'last': 'Aaj 5km run karein kya? 🏃', 'time': '2m'},
      {'id': 'riya_03', 'name': 'Riya', 'last': 'Midnight Runner mast beat hai! 🎧', 'time': '14m'},
      {'id': 'kabir_04', 'name': 'Kabir', 'last': 'Streak 12 days complete 🔥', 'time': '1h'},
    ];

    return ListView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.only(top: 100, bottom: 110),
      children: [
        // iOS Stories Strip
        SizedBox(
          height: 106,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            itemCount: _stories.length,
            itemBuilder: (context, index) {
              final s = _stories[index];
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2.5),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFF0A84FF), Color(0xFF5E5CE6), Color(0xFFFF375F)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 30,
                        backgroundColor: iosBg,
                        child: CircleAvatar(
                          radius: 27,
                          backgroundColor: iosCard,
                          child: Text(s['emoji']!, style: const TextStyle(fontSize: 22)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s['name']!,
                      style: TextStyle(color: iosText, fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        // iOS Grouped DM List
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: iosCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: iosBorder),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: peers.length,
            separatorBuilder: (_, __) => Divider(height: 0.5, indent: 72, color: iosBorder),
            itemBuilder: (context, i) {
              final p = peers[i];
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                leading: CircleAvatar(
                  radius: 24,
                  backgroundColor: iosBlue.withOpacity(0.18),
                  child: Text(
                    p['name']![0],
                    style: TextStyle(color: iosBlue, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
                title: Text(
                  p['name']!,
                  style: TextStyle(color: iosText, fontWeight: FontWeight.w600, fontSize: 16),
                ),
                subtitle: Text(
                  p['last']!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: iosSubText, fontSize: 14),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(p['time']!, style: TextStyle(color: iosSubText, fontSize: 12)),
                    const SizedBox(height: 4),
                    Icon(Icons.chevron_right_rounded, color: iosSubText, size: 18),
                  ],
                ),
                onTap: () => setState(() {
                  _selectedPeerId = p['id'];
                  _selectedPeerName = p['name'];
                }),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildChatRoomView(
    Color iosBg,
    Color iosCard,
    Color iosBlue,
    Color iosBorder,
    Color iosText,
    Color iosSubText,
  ) {
    final roomId = _chatRoomId(widget.currentUserId, _selectedPeerId!);

    return Column(
      children: [
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _db
                .collection('chats')
                .doc(roomId)
                .collection('messages')
                .orderBy('timestamp', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Text(
                    'Say hi to $_selectedPeerName 👋',
                    style: TextStyle(color: iosSubText, fontSize: 15),
                  ),
                );
              }
              final docs = snapshot.data!.docs;
              return ListView.builder(
                reverse: true,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(14, 100, 14, 14),
                itemCount: docs.length,
                itemBuilder: (context, i) {
                  final data = docs[i].data() as Map<String, dynamic>;
                  final isMe = data['senderId'] == widget.currentUserId;
                  return Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.75,
                      ),
                      decoration: BoxDecoration(
                        color: isMe ? iosBlue : iosCard,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(20),
                          topRight: const Radius.circular(20),
                          bottomLeft: Radius.circular(isMe ? 20 : 5),
                          bottomRight: Radius.circular(isMe ? 5 : 20),
                        ),
                      ),
                      child: Text(
                        data['text'] ?? '',
                        style: TextStyle(
                          color: isMe ? Colors.white : iosText,
                          fontSize: 15.5,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        // iOS Frosted Glass Message Input Bar
        ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 26),
              decoration: BoxDecoration(
                color: iosBg.withOpacity(0.75),
                border: Border(top: BorderSide(color: iosBorder, width: 0.5)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: iosCard,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: iosBorder),
                      ),
                      child: TextField(
                        controller: _msgController,
                        style: TextStyle(color: iosText, fontSize: 15.5),
                        decoration: InputDecoration(
                          hintText: 'iMessage...',
                          hintStyle: TextStyle(color: iosSubText),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: iosBlue, shape: BoxShape.circle),
                      child: const Icon(Icons.arrow_upward_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
