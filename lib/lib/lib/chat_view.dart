import 'package:flutter/material.dart';
import 'theme.dart';

/// VIEW 3: Social Chat Division + 2.5D Avatar Stories & Run Cards
class ChatView extends StatefulWidget {
  final PulseTheme t;
  const ChatView({super.key, required this.t});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final List> _stories = const [
    {'emoji': '🎧', 'name': 'Aarav', 'live': true, 'status': 'Running 5K'},
    {'emoji': '🔥', 'name': 'Danish', 'live': true, 'status': 'On Streak'},
    {'emoji': '⚡', 'name': 'Kabir', 'live': false, 'status': 'Rest Day'},
    {'emoji': '🌟', 'name': 'kekra', 'live': false, 'status': 'Cycling'},
    {'emoji': '🚀', 'name': 'Satyam', 'live': true, 'status': 'Pace 5:10'},
  ];

  final List> _chats = const [
    {
      'emoji': '🎧',
      'name': 'Aarav',
      'msg': 'Just crushed a 5K! Check my route 🏃',
      'time': 'Now',
      'badge': '5.0 km',
    },
    {
      'emoji': '🔥',
      'name': 'Riya',
      'msg': 'Morning run tomorrow at 6:30?',
      'time': '12m',
      'badge': '',
    },
    {
      'emoji': '⚡',
      'name': 'Kabir',
      'msg': 'That Midnight Runner playlist hits hard!',
      'time': '1h',
      'badge': '',
    },
    {
      'emoji': '🌟',
      'name': 'Meera',
      'msg': 'Cycling streak day 7 complete 🚴',
      'time': '3h',
      'badge': '14.2 km',
    },
  ];

  void _showAddIdSheet() {
    final t = widget.t;
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            border: Border.all(color: t.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: t.border, borderRadius: BorderRadius.circular(99)),
                ),
              ),
              const SizedBox(height: 16),
              Text('Add Runner by @id', style: TextStyle(color: t.text, fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                style: TextStyle(color: t.text),
                decoration: InputDecoration(
                  hintText: '@username',
                  hintStyle: TextStyle(color: t.muted),
                  filled: true,
                  fillColor: t.surface2,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: t.border),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: t.accent,
                    foregroundColor: t.onAccent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Send Invite', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 104),
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Let's Stay Connected", style: TextStyle(color: t.text, fontSize: 22, fontWeight: FontWeight.w800)),
            GestureDetector(
              onTap: _showAddIdSheet,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: t.border),
                ),
                child: Text('+ Add @id', style: TextStyle(color: t.accent, fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 2.5D Avatar Stories Row
        SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _stories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (_, i) {
              final s = _stories[i];
              final isLive = s['live'] as bool;
              return Column(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: t.surface2,
                      border: Border.all(color: isLive ? t.accent : t.border, width: 2.2),
                      boxShadow: isLive
                          ? [BoxShadow(color: t.accent.withOpacity(0.28), blurRadius: 10)]
                          : null,
                    ),
                    child: Center(child: Text(s['emoji'] as String, style: const TextStyle(fontSize: 24))),
                  ),
                  const SizedBox(height: 5),
                  Text(s['name'] as String, style: TextStyle(color: t.text, fontSize: 11, fontWeight: FontWeight.w600)),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),

        // Recent Chats
        Text('Squad Feed', style: TextStyle(color: t.text, fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        ..._chats.map((c) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: t.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: t.surface2,
                      border: Border.all(color: t.border),
                    ),
                    child: Center(child: Text(c['emoji']!, style: const TextStyle(fontSize: 20))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(c['name']!, style: TextStyle(color: t.text, fontWeight: FontWeight.w700, fontSize: 14)),
                            Text(c['time']!, style: TextStyle(color: t.muted, fontSize: 11)),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                c['msg']!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: t.muted, fontSize: 12),
                              ),
                            ),
                            if (c['badge']!.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: t.accentSoft,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  c['badge']!,
                                  style: TextStyle(color: t.accent, fontSize: 10, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }
}
