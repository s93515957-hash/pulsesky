import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'theme.dart';

/// PULSE SKY — SKY CHAT CORE (Phase 1)
/// Zero-Lag Dual-Tone Liquid Glass | 1-to-1 DM | 24h Stories | QR Pairing | Mood Rating
class ChatView extends StatefulWidget {
  final PulseTheme t;
  const ChatView({super.key, required this.t});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> with SingleTickerProviderStateMixin {
  String? _myHandle;
  String _myName = 'Pulse Runner';
  String _myBio = 'One World. Every Connection.';
  String _myEmoji = '🚀';
  bool _loadingProfile = true;
  int _filterIndex = 0; // 0: All, 1: Stories, 2: Top Rated
  String _searchQuery = '';
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _loadMyProfile();
  }

  Future<void> _loadMyProfile() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _myHandle = prefs.getString('pulse_my_handle');
        _myName = prefs.getString('pulse_my_name') ?? 'Pulse Runner';
        _myBio = prefs.getString('pulse_my_bio') ?? 'One World. Every Connection.';
        _myEmoji = prefs.getString('pulse_my_emoji') ?? '🚀';
        _loadingProfile = false;
      });
    }
  }

  String _makeRoomId(String a, String b) {
    final list = [a.toLowerCase(), b.toLowerCase()]..sort();
    return '${list[0]}__${list[1]}';
  }

  /// Zero-Lag Dual-Tone Liquid Glass Card (no heavy BackdropFilter blur)
  Widget _dualCard({
    required Widget child,
    double radius = 22,
    EdgeInsetsGeometry padding = const EdgeInsets.all(14),
    bool active = false,
  }) {
    final t = widget.t;
    final isDark = ThemeData.estimateBrightnessForColor(t.bg) == Brightness.dark;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  Colors.white.withOpacity(active ? 0.12 : 0.06),
                  t.surface.withOpacity(0.92),
                  t.surface.withOpacity(0.80),
                ]
              : [
                  Colors.white,
                  t.surface.withOpacity(0.96),
                ],
        ),
        border: Border.all(
          color: active
              ? t.accent.withOpacity(0.55)
              : (isDark ? Colors.white.withOpacity(0.10) : Colors.black.withOpacity(0.08)),
          width: active ? 1.4 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: active
                ? t.accent.withOpacity(isDark ? 0.18 : 0.12)
                : Colors.black.withOpacity(isDark ? 0.18 : 0.05),
            blurRadius: active ? 14 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
  Future<void> _saveMyProfile({
    required String rawHandle,
    required String name,
    required String bio,
    required String emoji,
  }) async {
    final handle = rawHandle.trim().toLowerCase().replaceAll('@', '').replaceAll(' ', '');
    if (handle.length < 3) return;

    final finalName = name.trim().isEmpty ? 'Pulse Runner' : name.trim();
    final finalBio = bio.trim().isEmpty ? 'One World. Every Connection.' : bio.trim();

    await FirebaseFirestore.instance.collection('users').doc(handle).set({
      'handle': handle,
      'name': finalName,
      'bio': finalBio,
      'emoji': emoji,
      'ratingAvg': 5.0,
      'ratingCount': 0,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pulse_my_handle', handle);
    await prefs.setString('pulse_my_name', finalName);
    await prefs.setString('pulse_my_bio', finalBio);
    await prefs.setString('pulse_my_emoji', emoji);

    if (mounted) {
      setState(() {
        _myHandle = handle;
        _myName = finalName;
        _myBio = finalBio;
        _myEmoji = emoji;
      });
    }
  }

  /// Instagram-style Profile Editor Sheet
  void _showEditProfileSheet() {
    final t = widget.t;
    final nameCtrl = TextEditingController(text: _myName);
    final bioCtrl = TextEditingController(text: _myBio);
    String selectedEmoji = _myEmoji;
    final emojis = ['🚀', '🔥', '🎧', '⚡', '🌟', '🏃', '💎', '🦋'];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 14,
            right: 14,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: _dualCard(
            radius: 28,
            active: true,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: t.muted.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Edit Profile (@$_myHandle)',
                  style: TextStyle(color: t.text, fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: emojis.map((e) {
                    final on = e == selectedEmoji;
                    return GestureDetector(
                      onTap: () => setSheet(() => selectedEmoji = e),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: on ? t.accent.withOpacity(0.22) : t.bg.withOpacity(0.4),
                          border: Border.all(
                            color: on ? t.accent : t.border,
                            width: on ? 1.8 : 1,
                          ),
                        ),
                        child: Center(child: Text(e, style: const TextStyle(fontSize: 19))),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  style: TextStyle(color: t.text),
                  decoration: InputDecoration(
                    labelText: 'Display Name',
                    labelStyle: TextStyle(color: t.muted),
                    filled: true,
                    fillColor: t.bg.withOpacity(0.35),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: t.border),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bioCtrl,
                  style: TextStyle(color: t.text),
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Bio',
                    labelStyle: TextStyle(color: t.muted),
                    filled: true,
                    fillColor: t.bg.withOpacity(0.35),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: t.border),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      await _saveMyProfile(
                        rawHandle: _myHandle!,
                        name: nameCtrl.text,
                        bio: bioCtrl.text,
                        emoji: selectedEmoji,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: t.accent,
                      foregroundColor: t.onAccent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Save Profile', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// QR Code Pairing Card Sheet
  void _showQrSheet() {
    final t = widget.t;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: _dualCard(
          radius: 28,
          active: true,
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Pair with @$_myHandle',
                style: TextStyle(color: t.text, fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'Dost ko yeh QR code dikhayein ya @$_myHandle search karwayein.',
                textAlign: TextAlign.center,
                style: TextStyle(color: t.muted, fontSize: 12),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: QrImageView(
                  data: 'pulsesky://dm/$_myHandle',
                  version: QrVersions.auto,
                  size: 170,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'pulsesky://dm/$_myHandle',
                style: TextStyle(color: t.accent, fontWeight: FontWeight.w700, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Connect New Friend by @id
  void _showAddIdSheet() {
    final t = widget.t;
    final ctrl = TextEditingController();
    String? errorMsg;
    bool searching = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 14,
            right: 14,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: _dualCard(
            radius: 28,
            active: true,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Connect by @id',
                  style: TextStyle(color: t.text, fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ctrl,
                  style: TextStyle(color: t.text),
                  decoration: InputDecoration(
                    prefixText: '@ ',
                    prefixStyle: TextStyle(color: t.accent, fontWeight: FontWeight.w800),
                    hintText: 'username',
                    hintStyle: TextStyle(color: t.muted),
                    filled: true,
                    fillColor: t.bg.withOpacity(0.35),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: t.border),
                    ),
                  ),
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 8),
                  Text(errorMsg!, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: searching
                        ? null
                        : () async {
                            final peer = ctrl.text.trim().toLowerCase().replaceAll('@', '').replaceAll(' ', '');
                            if (peer.isEmpty || peer == _myHandle) {
                              setSheet(() => errorMsg = 'Sahi dost ki @id dalein.');
                              return;
                            }
                            setSheet(() {
                              searching = true;
                              errorMsg = null;
                            });
                            final doc = await FirebaseFirestore.instance.collection('users').doc(peer).get();
                            if (!doc.exists) {
                              setSheet(() {
                                searching = false;
                                errorMsg = '@$peer PulseSky par nahi mila.';
                              });
                              return;
                            }
                            final peerEmoji = (doc.data()?['emoji'] ?? '🏃').toString();
                            final roomId = _makeRoomId(_myHandle!, peer);

                            await FirebaseFirestore.instance.collection('dm_rooms').doc(roomId).set({
                              'users': [_myHandle!, peer],
                              'emojis': {_myHandle!: _myEmoji, peer: peerEmoji},
                              'lastMsg': 'Connected on PulseSky!',
                              'updatedAt': FieldValue.serverTimestamp(),
                            }, SetOptions(merge: true));

                            if (ctx.mounted) Navigator.pop(ctx);
                            if (mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => _PrivateDmScreen(
                                    t: t,
                                    roomId: roomId,
                                    myHandle: _myHandle!,
                                    peerHandle: peer,
                                    peerEmoji: peerEmoji,
                                  ),
                                ),
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: t.accent,
                      foregroundColor: t.onAccent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      searching ? 'Connecting...' : 'Open Private DM',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  /// 1. 24-Hour Live Story / Status Upload Sheet
  void _showAddStorySheet() {
    final t = widget.t;
    final ctrl = TextEditingController();
    bool posting = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 14,
            right: 14,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: _dualCard(
            radius: 28,
            active: true,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: t.muted.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Share 24h Story / Status',
                  style: TextStyle(color: t.text, fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'Aapki story 24 ghante tak sabhi friends ko live dikhegi.',
                  style: TextStyle(color: t.muted, fontSize: 12),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ctrl,
                  style: TextStyle(color: t.text),
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'e.g. 5K Morning run done! Pace 5:20 🔥',
                    hintStyle: TextStyle(color: t.muted),
                    filled: true,
                    fillColor: t.bg.withOpacity(0.35),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: t.border),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: posting
                        ? null
                        : () async {
                            final text = ctrl.text.trim();
                            if (text.isEmpty || _myHandle == null) return;
                            setSheet(() => posting = true);
                            await FirebaseFirestore.instance.collection('stories').doc(_myHandle).set({
                              'handle': _myHandle,
                              'name': _myName,
                              'emoji': _myEmoji,
                              'text': text,
                              'createdAt': FieldValue.serverTimestamp(),
                            });
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: t.accent,
                      foregroundColor: t.onAccent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      posting ? 'Posting...' : 'Post Live Story',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 2. Full-Screen Story Viewer Dialog
  void _viewStory(Map<String, dynamic> s) {
    final t = widget.t;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(18),
        child: _dualCard(
          radius: 30,
          active: true,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text((s['emoji'] ?? '🚀').toString(), style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (s['name'] ?? 'Runner').toString(),
                          style: TextStyle(color: t.text, fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                        Text(
                          '@${s['handle'] ?? ''}',
                          style: TextStyle(color: t.accent, fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: Icon(Icons.close_rounded, color: t.muted),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                (s['text'] ?? '').toString(),
                textAlign: TextAlign.center,
                style: TextStyle(color: t.text, fontSize: 20, fontWeight: FontWeight.w700, height: 1.4),
              ),
              const SizedBox(height: 26),
              Text(
                'Live Story · Auto-hides in 24h',
                style: TextStyle(color: t.muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;

    if (_loadingProfile) {
      return Center(child: CircularProgressIndicator(color: t.accent, strokeWidth: 2.5));
    }

    // First-time @id onboarding
    if (_myHandle == null) {
      final ctrl = TextEditingController();
      final nameCtrl = TextEditingController();
      String selectedEmoji = '🚀';
      final emojis = ['🚀', '🔥', '🎧', '⚡', '🌟', '🏃'];

      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: StatefulBuilder(
            builder: (_, setLocal) => _dualCard(
              radius: 28,
              active: true,
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('PulseSky Identity', style: TextStyle(color: t.text, fontSize: 21, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(
                    'Unique @id banayein private chat, QR pairing aur live stories ke liye.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: t.muted, fontSize: 12.5),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    children: emojis.map((e) {
                      final active = e == selectedEmoji;
                      return GestureDetector(
                        onTap: () => setLocal(() => selectedEmoji = e),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: active ? t.accent.withOpacity(0.22) : t.bg.withOpacity(0.4),
                            border: Border.all(color: active ? t.accent : t.border, width: active ? 1.8 : 1),
                          ),
                          child: Center(child: Text(e, style: const TextStyle(fontSize: 20))),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameCtrl,
                    style: TextStyle(color: t.text),
                    decoration: InputDecoration(
                      hintText: 'Display Name (e.g. Satyam)',
                      hintStyle: TextStyle(color: t.muted),
                      filled: true,
                      fillColor: t.bg.withOpacity(0.35),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: t.border),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: ctrl,
                    style: TextStyle(color: t.text),
                    decoration: InputDecoration(
                      prefixText: '@ ',
                      prefixStyle: TextStyle(color: t.accent, fontWeight: FontWeight.w800),
                      hintText: 'satyam',
                      hintStyle: TextStyle(color: t.muted),
                      filled: true,
                      fillColor: t.bg.withOpacity(0.35),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: t.border),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _saveMyProfile(
                        rawHandle: ctrl.text,
                        name: nameCtrl.text,
                        bio: 'One World. Every Connection.',
                        emoji: selectedEmoji,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: t.accent,
                        foregroundColor: t.onAccent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Start PulseSky', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Main Dual-Tone Zero-Lag Inbox
    return ListView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
      children: [
        // Top Header: Profile + QR + Add @id
        Row(
          children: [
            GestureDetector(
              onTap: _showEditProfileSheet,
              child: AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (_, __) => Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.accent.withOpacity(0.16 + (_pulseCtrl.value * 0.10)),
                    border: Border.all(color: t.accent.withOpacity(0.65), width: 1.5),
                  ),
                  child: Center(child: Text(_myEmoji, style: const TextStyle(fontSize: 20))),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: _showEditProfileSheet,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_myName, style: TextStyle(color: t.text, fontSize: 16, fontWeight: FontWeight.w800)),
                    Text('@$_myHandle · Tap to edit', style: TextStyle(color: t.muted, fontSize: 11.5)),
                  ],
                ),
              ),
            ),
            GestureDetector(
              onTap: _showQrSheet,
              child: _dualCard(
                radius: 999,
                padding: const EdgeInsets.all(10),
                child: Icon(Icons.qr_code_2_rounded, color: t.text, size: 20),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _showAddIdSheet,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                decoration: BoxDecoration(
                  color: t.accent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text('+ @id', style: TextStyle(color: t.onAccent, fontSize: 12, fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Search Capsule
        _dualCard(
          radius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          child: TextField(
            style: TextStyle(color: t.text, fontSize: 13.5),
            onChanged: (v) => setState(() => _searchQuery = v.trim().toLowerCase()),
            decoration: InputDecoration(
              icon: Icon(Icons.search_rounded, color: t.muted, size: 20),
              hintText: 'Search chats or @id...',
              hintStyle: TextStyle(color: t.muted, fontSize: 13),
              border: InputBorder.none,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Filter Pills
        Row(
          children: ['All', 'Stories', 'Top Rated'].asMap().entries.map((e) {
            final active = _filterIndex == e.key;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _filterIndex = e.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: active ? t.accent : t.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: active ? t.accent : t.border),
                  ),
                  child: Text(
                    e.value,
                    style: TextStyle(
                      color: active ? t.onAccent : t.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),

        // Real-Time 24h Live Stories Row
        SizedBox(
          height: 86,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('stories')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              final now = DateTime.now();
              final liveStories = (snapshot.data?.docs ?? [])
                  .map((d) => d.data() as Map<String, dynamic>)
                  .where((s) {
                final ts = s['createdAt'] as Timestamp?;
                if (ts == null) return true;
                return now.difference(ts.toDate()).inHours < 24;
              }).toList();

              return ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: GestureDetector(
                      onTap: _showAddStorySheet,
                      child: Column(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: t.surface,
                              border: Border.all(color: t.accent, width: 2.0),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Text(_myEmoji, style: const TextStyle(fontSize: 22)),
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(color: t.accent, shape: BoxShape.circle),
                                    child: Icon(Icons.add, size: 12, color: t.onAccent),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text('Your Story', style: TextStyle(color: t.text, fontSize: 11, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                  ...liveStories.map((s) => Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: GestureDetector(
                          onTap: () => _viewStory(s),
                          child: Column(
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: t.surface,
                                  border: Border.all(color: t.accent, width: 2.2),
                                ),
                                child: Center(
                                  child: Text((s['emoji'] ?? '🔥').toString(), style: const TextStyle(fontSize: 22)),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text('@${s['handle']}', style: TextStyle(color: t.text, fontSize: 11, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      )),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        // Real-Time Private DM Rooms List
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('dm_rooms')
              .where('users', arrayContains: _myHandle)
              .orderBy('updatedAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator(color: t.accent, strokeWidth: 2.2)),
              );
            }
            final docs = (snapshot.data?.docs ?? []).where((doc) {
              if (_searchQuery.isEmpty) return true;
              final d = doc.data() as Map<String, dynamic>;
              final users = List<String>.from(d['users'] ?? []);
              return users.any((u) => u.toLowerCase().contains(_searchQuery));
            }).toList();

            if (docs.isEmpty) {
              return _dualCard(
                radius: 24,
                padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 18),
                child: Text(
                  'Abhi koi private chat nahi hai.\nUpar "+ @id" ya QR code se dost ko connect karein!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: t.muted, fontSize: 13, height: 1.4),
                ),
              );
            }

            return Column(
              children: docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final users = List<String>.from(data['users'] ?? []);
                final peer = users.firstWhere((u) => u != _myHandle, orElse: () => 'runner');
                final emojis = Map<String, dynamic>.from(data['emojis'] ?? {});
                final peerEmoji = (emojis[peer] ?? '🏃').toString();
                final lastMsg = (data['lastMsg'] ?? '').toString();

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => _PrivateDmScreen(
                          t: t,
                          roomId: doc.id,
                          myHandle: _myHandle!,
                          peerHandle: peer,
                          peerEmoji: peerEmoji,
                        ),
                      ),
                    ),
                    child: _dualCard(
                      radius: 22,
                      padding: const EdgeInsets.all(13),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: t.accent.withOpacity(0.14),
                              border: Border.all(color: t.accent.withOpacity(0.35)),
                            ),
                            child: Center(child: Text(peerEmoji, style: const TextStyle(fontSize: 21))),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '@$peer',
                                  style: TextStyle(color: t.text, fontWeight: FontWeight.w800, fontSize: 14.5),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  lastMsg,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: t.muted, fontSize: 12.5),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, color: t.muted),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

/// Separate 1-to-1 Private Chat Screen with Mood Rating Button
class _PrivateDmScreen extends StatefulWidget {
  final PulseTheme t;
  final String roomId;
  final String myHandle;
  final String peerHandle;
  final String peerEmoji;

  const _PrivateDmScreen({
    required this.t,
    required this.roomId,
    required this.myHandle,
    required this.peerHandle,
    required this.peerEmoji,
  });

  @override
  State<_PrivateDmScreen> createState() => _PrivateDmScreenState();
}

class _PrivateDmScreenState extends State<_PrivateDmScreen> {
  final TextEditingController _ctrl = TextEditingController();

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    _ctrl.clear();

    final roomRef = FirebaseFirestore.instance.collection('dm_rooms').doc(widget.roomId);
    await roomRef.collection('messages').add({
      'sender': widget.myHandle,
      'text': text,
      'time': FieldValue.serverTimestamp(),
    });
    await roomRef.update({
      'lastMsg': text,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  void _openMoodRating() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _MoodRatingSheet(
        t: widget.t,
        peerHandle: widget.peerHandle,
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return Scaffold(
      backgroundColor: t.bg,
      appBar: AppBar(
        backgroundColor: t.surface,
        elevation: 0,
        iconTheme: IconThemeData(color: t.text),
        title: Row(
          children: [
            Text(widget.peerEmoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Text(
              '@${widget.peerHandle}',
              style: TextStyle(color: t.text, fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _openMoodRating,
            icon: Icon(Icons.star_rounded, color: t.accent),
            tooltip: 'Rate @${widget.peerHandle}',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('dm_rooms')
                  .doc(widget.roomId)
                  .collection('messages')
                  .orderBy('time', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Text('Say hi to @${widget.peerHandle} 👋', style: TextStyle(color: t.muted)),
                  );
                }
                final docs = snapshot.data!.docs;
                return ListView.builder(
                  reverse: true,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(14),
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final m = docs[i].data() as Map<String, dynamic>;
                    final isMe = m['sender'] == widget.myHandle;
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.74),
                        decoration: BoxDecoration(
                          color: isMe ? t.accent : t.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: isMe ? Colors.transparent : t.border),
                        ),
                        child: Text(
                          (m['text'] ?? '').toString(),
                          style: TextStyle(color: isMe ? t.onAccent : t.text, fontSize: 14),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      style: TextStyle(color: t.text),
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Message @${widget.peerHandle}...',
                        hintStyle: TextStyle(color: t.muted),
                        filled: true,
                        fillColor: t.surface,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(999),
                          borderSide: BorderSide(color: t.border),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _send,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: t.accent, shape: BoxShape.circle),
                      child: Icon(Icons.arrow_upward_rounded, color: t.onAccent),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
/// Animated 1-5 Star Mood Rating Sheet (Sad / Cry / Okay / Cool / Love It)
class _MoodRatingSheet extends StatefulWidget {
  final PulseTheme t;
  final String peerHandle;

  const _MoodRatingSheet({
    required this.t,
    required this.peerHandle,
  });

  @override
  State<_MoodRatingSheet> createState() => _MoodRatingSheetState();
}

class _MoodRatingSheetState extends State<_MoodRatingSheet> {
  int _stars = 5;
  bool _saving = false;

  static const _moods = [
    {'emoji': '😞', 'label': 'Sad', 'color': Color(0xFFFFD54F)},
    {'emoji': '😭', 'label': 'Cry', 'color': Color(0xFFFFCA28)},
    {'emoji': '😐', 'label': 'Okay', 'color': Color(0xFFFFC107)},
    {'emoji': '🤓', 'label': 'Cool', 'color': Color(0xFFFFB300)},
    {'emoji': '😍', 'label': 'Love It', 'color': Color(0xFFFFA000)},
  ];

  Future<void> _submit() async {
    setState(() => _saving = true);
    final ref = FirebaseFirestore.instance.collection('users').doc(widget.peerHandle);
    await FirebaseFirestore.instance.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data() ?? {};
      final oldAvg = (data['ratingAvg'] ?? 5.0) as num;
      final oldCount = (data['ratingCount'] ?? 0) as int;
      final newCount = oldCount + 1;
      final newAvg = ((oldAvg * oldCount) + _stars) / newCount;
      tx.set(ref, {
        'ratingAvg': newAvg,
        'ratingCount': newCount,
      }, SetOptions(merge: true));
    });
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final mood = _moods[_stars - 1];
    final bgColor = mood['color'] as Color;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'How was your vibe with @${widget.peerHandle}?',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 18),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
              child: Text(
                mood['emoji'] as String,
                key: ValueKey(_stars),
                style: const TextStyle(fontSize: 82),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              mood['label'] as String,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                final filled = i < _stars;
                return IconButton(
                  onPressed: () => setState(() => _stars = i + 1),
                  icon: Icon(
                    filled ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: Colors.black87,
                    size: 36,
                  ),
                );
              }),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                child: Text(
                  _saving ? 'Saving...' : 'Submit',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
