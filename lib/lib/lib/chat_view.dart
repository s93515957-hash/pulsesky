import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme.dart';

/// Instagram-Style 1-to-1 Private DM Chat (iOS Liquid Water Glass UI)
class ChatView extends StatefulWidget {
  final PulseTheme t;
  const ChatView({super.key, required this.t});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> with TickerProviderStateMixin {
  String? _myHandle;
  String _myEmoji = '🚀';
  bool _loadingProfile = true;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _loadMyHandle();
  }

  Future<void> _loadMyHandle() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('pulse_my_handle');
    final emoji = prefs.getString('pulse_my_emoji') ?? '🚀';
    if (mounted) {
      setState(() {
        _myHandle = saved;
        _myEmoji = emoji;
        _loadingProfile = false;
      });
    }
  }

  String _makeRoomId(String a, String b) {
    final list = [a.toLowerCase(), b.toLowerCase()]..sort();
    return '${list[0]}__${list[1]}';
  }

  Widget _liquidGlass({
    required Widget child,
    double radius = 22,
    EdgeInsetsGeometry padding = const EdgeInsets.all(14),
    double blur = 18,
    bool highlight = false,
  }) {
    final t = widget.t;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(highlight ? 0.22 : 0.14),
                t.surface.withOpacity(0.55),
                t.surface.withOpacity(0.32),
              ],
            ),
            border: Border.all(
              color: Colors.white.withOpacity(highlight ? 0.35 : 0.20),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
              if (highlight)
                BoxShadow(
                  color: t.accent.withOpacity(0.18),
                  blurRadius: 16,
                  spreadRadius: -2,
                ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }

  Future<void> _createMyId(String rawHandle, String emoji) async {
    final handle = rawHandle.trim().toLowerCase().replaceAll('@', '').replaceAll(' ', '');
    if (handle.length < 3) return;

    await FirebaseFirestore.instance.collection('users').doc(handle).set({
      'handle': handle,
      'emoji': emoji,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pulse_my_handle', handle);
    await prefs.setString('pulse_my_emoji', emoji);

    if (mounted) {
      setState(() {
        _myHandle = handle;
        _myEmoji = emoji;
      });
    }
  }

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
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 14,
            right: 14,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
          ),
          child: _liquidGlass(
            radius: 30,
            blur: 28,
            highlight: true,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.35),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Connect by @id',
                  style: TextStyle(color: t.text, fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'Apne dost ki exact @id dalein private chat ke liye.',
                  style: TextStyle(color: t.muted, fontSize: 12.5),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: ctrl,
                  style: TextStyle(color: t.text),
                  decoration: InputDecoration(
                    hintText: '@username',
                    hintStyle: TextStyle(color: t.muted),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.08),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.22)),
                    ),
                  ),
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 8),
                  Text(errorMsg!, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: searching
                        ? null
                        : () async {
                            final peer = ctrl.text.trim().toLowerCase().replaceAll('@', '').replaceAll(' ', '');
                            if (peer.isEmpty || peer == _myHandle) {
                              setSheetState(() => errorMsg = 'Sahi dost ki @id dalein.');
                              return;
                            }
                            setSheetState(() {
                              searching = true;
                              errorMsg = null;
                            });
                            final doc = await FirebaseFirestore.instance.collection('users').doc(peer).get();
                            if (!doc.exists) {
                              setSheetState(() {
                                searching = false;
                                errorMsg = '@$peer abhi PulseSky par nahi mila.';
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
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                    child: Text(
                      searching ? 'Searching...' : 'Open Private Chat',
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

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;

    if (_loadingProfile) {
      return Center(child: CircularProgressIndicator(color: t.accent));
    }

    // Step 1: First-time @id creation screen
    if (_myHandle == null) {
      final ctrl = TextEditingController();
      String selectedEmoji = '🚀';
      final emojis = ['🚀', '🔥', '🎧', '⚡', '🌟', '🏃'];

      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: StatefulBuilder(
            builder: (_, setLocal) => _liquidGlass(
              radius: 28,
              blur: 24,
              highlight: true,
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Apni PulseSky @id Banayein',
                    style: TextStyle(color: t.text, fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Is ID se aap kisi bhi dost se private 1-to-1 chat kar sakte hain.',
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
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: active ? t.accent.withOpacity(0.28) : Colors.white.withOpacity(0.08),
                            border: Border.all(color: active ? t.accent : Colors.white.withOpacity(0.2)),
                          ),
                          child: Center(child: Text(e, style: const TextStyle(fontSize: 20))),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: ctrl,
                    style: TextStyle(color: t.text),
                    decoration: InputDecoration(
                      prefixText: '@ ',
                      prefixStyle: TextStyle(color: t.accent, fontWeight: FontWeight.w800),
                      hintText: 'satyam',
                      hintStyle: TextStyle(color: t.muted),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.08),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _createMyId(ctrl.text, selectedEmoji),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: t.accent,
                        foregroundColor: t.onAccent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      child: const Text('Start Private DMs', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Step 2: Instagram-style DM Inbox
    return Stack(
      children: [
        Positioned(
          top: -40,
          left: -30,
          child: AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, __) => Container(
              width: 190 + (_pulseCtrl.value * 25),
              height: 190 + (_pulseCtrl.value * 25),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [t.accent.withOpacity(0.28), t.accent.withOpacity(0.0)],
                ),
              ),
            ),
          ),
        ),
        ListView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 104),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '@$_myHandle',
                      style: TextStyle(color: t.text, fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    Text('Private Direct Messages', style: TextStyle(color: t.muted, fontSize: 12)),
                  ],
                ),
                GestureDetector(
                  onTap: _showAddIdSheet,
                  child: _liquidGlass(
                    radius: 999,
                    blur: 16,
                    highlight: true,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Text(
                      '+ Add @id',
                      style: TextStyle(color: t.accent, fontSize: 12, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('dm_rooms')
                  .where('users', arrayContains: _myHandle)
                  .orderBy('updatedAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: Padding(padding: const EdgeInsets.all(24), child: CircularProgressIndicator(color: t.accent)));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _liquidGlass(
                    radius: 24,
                    padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 18),
                    child: Text(
                      'Abhi koi private chat nahi hai.\nUpar "+ Add @id" par tap karke kisi dost se connect karein!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: t.muted, fontSize: 13, height: 1.45),
                    ),
                  );
                }

                final docs = snapshot.data!.docs;
                return Column(
                  children: docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final users = List<String>.from(data['users'] ?? []);
                    final peer = users.firstWhere((u) => u != _myHandle, orElse: () => 'user');
                    final emojis = Map<String, dynamic>.from(data['emojis'] ?? {});
                    final peerEmoji = (emojis[peer] ?? '🏃').toString();
                    final lastMsg = (data['lastMsg'] ?? '').toString();

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 11),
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
                        child: _liquidGlass(
                          radius: 22,
                          blur: 18,
                          padding: const EdgeInsets.all(13),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withOpacity(0.10),
                                  border: Border.all(color: Colors.white.withOpacity(0.28)),
                                ),
                                child: Center(child: Text(peerEmoji, style: const TextStyle(fontSize: 21))),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('@$peer', style: TextStyle(color: t.text, fontWeight: FontWeight.w700, fontSize: 14.5)),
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
        ),
      ],
    );
  }
}

/// Separate 1-to-1 Private Chat Screen (Instagram DM Style)
class _PrivateDmScreen extends StatefulWidget {
  final PulseTheme t;
  final St
