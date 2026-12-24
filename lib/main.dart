import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:math' as math;
import 'chat_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Agar kisi widget me error aaye to crash ki jagah screen par dikhe
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: const Color(0xFF0B0E14),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: SelectableText(
              'UI Error:\n${details.exceptionAsString()}',
              style: const TextStyle(color: Colors.redAccent, fontSize: 13),
            ),
          ),
        ),
      ),
    );
  };

  String? startupError;
  try {
    await Firebase.initializeApp();
  } catch (e) {
    startupError = e.toString();
  }

  runApp(
    startupError != null
        ? MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              backgroundColor: const Color(0xFF0B0E14),
              body: SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: SelectableText(
                      'Startup Error:\n$startupError',
                      style: const TextStyle(color: Colors.redAccent, fontSize: 14),
                    ),
                  ),
                ),
              ),
            ),
          )
        : const PulseSkyApp(),
  );
}

/// 5 Locked Themes (Pure color variables = Zero Lag)
enum AppThemeType { midnight, ice, sunset, pastel, graphite }

class PulseTheme {
  final String name;
  final Color bg, surface, surface2, border, text, muted, accent, accent2, onAccent;
  const PulseTheme({
    required this.name,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.border,
    required this.text,
    required this.muted,
    required this.accent,
    required this.accent2,
    required this.onAccent,
  });

  static const map = {
    AppThemeType.midnight: PulseTheme(
      name: 'Midnight',
      bg: Color(0xFF0B0E14),
      surface: Color(0xFF141923),
      surface2: Color(0xFF1C2331),
      border: Color(0x14FFFFFF),
      text: Color(0xFFF5F7FA),
      muted: Color(0xFF8F9BB3),
      accent: Color(0xFF7C5CFF),
      accent2: Color(0xFF00D4FF),
      onAccent: Colors.white,
    ),
    AppThemeType.ice: PulseTheme(
      name: 'Ice Ocean',
      bg: Color(0xFF07131D),
      surface: Color(0xFF0E2233),
      surface2: Color(0xFF153147),
      border: Color(0x2491D7FF),
      text: Color(0xFFEAF6FF),
      muted: Color(0xFF85AFC9),
      accent: Color(0xFF38BDF8),
      accent2: Color(0xFF2DD4BF),
      onAccent: Color(0xFF041018),
    ),
    AppThemeType.sunset: PulseTheme(
      name: 'Sunset Rose',
      bg: Color(0xFF140B10),
      surface: Color(0xFF22131B),
      surface2: Color(0xFF2F1B26),
      border: Color(0x1FFFA0B4),
      text: Color(0xFFFFF3F6),
      muted: Color(0xFFC49BA8),
      accent: Color(0xFFFF5C8A),
      accent2: Color(0xFFFF9E5C),
      onAccent: Colors.white,
    ),
    AppThemeType.pastel: PulseTheme(
      name: 'Soft Pastel',
      bg: Color(0xFFF6F4FA),
      surface: Color(0xFFFFFFFF),
      surface2: Color(0xFFEDEAF5),
      border: Color(0x142D2346),
      text: Color(0xFF1E192B),
      muted: Color(0xFF6E6585),
      accent: Color(0xFF8B72FF),
      accent2: Color(0xFFFF8FB1),
      onAccent: Colors.white,
    ),
    AppThemeType.graphite: PulseTheme(
      name: 'Graphite',
      bg: Color(0xFF0E0E10),
      surface: Color(0xFF232327),
      surface2: Color(0xFF3E3E45),
      border: Color(0x1AFFFFFF),
      text: Color(0xFFF2F2F5),
      muted: Color(0xFF9A9AA6),
      accent: Color(0xFFF2F2F5),
      accent2: Color(0xFFC9C9D2),
      onAccent: Color(0xFF0E0E10),
    ),
  };
}
class PulseSkyApp extends StatefulWidget {
  const PulseSkyApp({super.key});
  @override
  State<PulseSkyApp> createState() => _PulseSkyAppState();
}

class _PulseSkyAppState extends State<PulseSkyApp> {
  AppThemeType _themeType = AppThemeType.midnight;

  void _cycleTheme() {
    setState(() {
      final values = AppThemeType.values;
      _themeType = values[(_themeType.index + 1) % values.length];
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = PulseTheme.map[_themeType]!;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PulseSky',
      theme: ThemeData(
        scaffoldBackgroundColor: t.bg,
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: SplashGate(theme: t, onCycleTheme: _cycleTheme),
    );
  }
}
/// 1. Pulse-to-Route Splash Screen (0.85s Zero-Lag Vector)
class SplashGate extends StatefulWidget {
  final PulseTheme theme;
  final VoidCallback onCycleTheme;
  const SplashGate({super.key, required this.theme, required this.onCycleTheme});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 850))
      ..forward()
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) {
          Future.delayed(const Duration(milliseconds: 220), () {
            if (mounted) setState(() => _done = true);
          });
        }
      });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) {
      return MainShell(theme: widget.theme, onCycleTheme: widget.onCycleTheme);
    }
    final t = widget.theme;
    return Scaffold(
      backgroundColor: t.bg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _ctrl,
              builder: (_, __) => CustomPaint(
                size: const Size(200, 80),
                painter: _PulsePainter(progress: _ctrl.value, c1: t.accent, c2: t.accent2),
              ),
            ),
            const SizedBox(height: 12),
            RichText(
              text: TextSpan(
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: t.text),
                children: [
                  const TextSpan(text: 'Pulse'),
                  TextSpan(text: 'Sky', style: TextStyle(color: t.accent)),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'ONE WORLD. EVERY CONNECTION.',
              style: TextStyle(fontSize: 10, letterSpacing: 1.4, color: t.muted, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _PulsePainter extends CustomPainter {
  final double progress;
  final Color c1, c2;
  _PulsePainter({required this.progress, required this.c1, required this.c2});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(10, 44)
      ..lineTo(52, 44)
      ..lineTo(68, 16)
      ..lineTo(86, 68)
      ..lineTo(104, 28)
      ..lineTo(118, 44)
      ..lineTo(148, 44)
      ..addOval(Rect.fromCircle(center: const Offset(164, 44), radius: 16));

    final metrics = path.computeMetrics().toList();
    final paint = Paint()
      ..shader = LinearGradient(colors: [c1, c2]).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final m in metrics) {
      final extract = m.extractPath(0, m.length * progress);
      canvas.drawPath(extract, paint);
    }
    if (progress > 0.72) {
      canvas.drawCircle(const Offset(164, 44), 5, Paint()..color = c1);
    }
  }

  @override
  bool shouldRepaint(covariant _PulsePainter old) => old.progress != progress;
}
/// 2. Main App Shell + Morphing Floating Capsule Nav
class MainShell extends StatefulWidget {
  final PulseTheme theme;
  final VoidCallback onCycleTheme;
  const MainShell({super.key, required this.theme, required this.onCycleTheme});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final pages = [
      _HomeView(t: t, onOpenRun: () => setState(() => _tab = 1)),
      _RunView(t: t),
      ChatView(t: t), // Live SKY Chat Core from lib/chat_view.dart
      _MusicView(t: t),
    ];

    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(colors: [t.accent, t.accent2]),
                          ),
                        ),
                        const SizedBox(width: 8),
                        RichText(
                          text: TextSpan(
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: t.text),
                            children: [
                              const TextSpan(text: 'Pulse'),
                              TextSpan(text: 'Sky', style: TextStyle(color: t.accent)),
                            ],
                          ),
                        ),
                      ]),
                      Row(children: [
                        GestureDetector(
                          onTap: widget.onCycleTheme,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: t.surface,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: t.border),
                            ),
                            child: Row(children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(colors: [t.accent, t.accent2]),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(t.name, style: TextStyle(color: t.text, fontSize: 12, fontWeight: FontWeight.w600)),
                            ]),
                          ),
                        ),
                        const SizedBox(width: 8),
                        CircleAvatar(
                          radius: 17,
                          backgroundColor: t.surface2,
                          child: const Text('😎', style: TextStyle(fontSize: 16)),
                        ),
                      ]),
                    ],
                  ),
                ),
                Expanded(child: pages[_tab]),
              ],
            ),

            // Morphing Floating Bottom Pill
            Positioned(
              left: 0,
              right: 0,
              bottom: 16,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: t.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: t.border),
                    boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 24, offset: Offset(0, 10))],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _navItem(0, Icons.home_rounded, 'Home', t),
                      _navItem(1, Icons.directions_run_rounded, 'Run', t),
                      _navItem(2, Icons.chat_bubble_rounded, 'Chat', t),
                      _navItem(3, Icons.music_note_rounded, 'Music', t),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem(int idx, IconData icon, String label, PulseTheme t) {
    final active = _tab == idx;
    return GestureDetector(
      onTap: () => setState(() => _tab = idx),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(horizontal: active ? 18 : 13, vertical: 10),
        decoration: BoxDecoration(
          color: active ? t.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: active ? t.onAccent : t.muted),
            if (active) ...[
              const SizedBox(width: 6),
              Text(label, style: TextStyle(color: t.onAccent, fontSize: 13, fontWeight: FontWeight.w700)),
            ],
          ],
        ),
      ),
    );
  }
}
/// VIEW 1: Home Dashboard
class _HomeView extends StatelessWidget {
  final PulseTheme t;
  final VoidCallback onOpenRun;
  const _HomeView({required this.t, required this.onOpenRun});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
      children: [
        Text('Today • Ready to move?', style: TextStyle(color: t.muted, fontSize: 13)),
        const SizedBox(height: 2),
        Text("Let's beat your pace", style: TextStyle(color: t.text, fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: t.border),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: t.accent.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text('Daily Goal', style: TextStyle(color: t.accent, fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(height: 8),
                    RichText(
                      text: TextSpan(children: [
                        TextSpan(text: '3.2', style: TextStyle(color: t.text, fontSize: 34, fontWeight: FontWeight.w800)),
                        TextSpan(text: ' / 5.0 km', style: TextStyle(color: t.muted, fontSize: 15, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                    const SizedBox(height: 4),
                    Text('184 kcal • 5\'42" avg pace', style: TextStyle(color: t.muted, fontSize: 12)),
                  ]),
                  SizedBox(
                    width: 72,
                    height: 72,
                    child: CustomPaint(
                      painter: _RingPainter(progress: 0.64, bg: t.surface2, fg: t.accent),
                      child: Center(
                        child: Text('64%', style: TextStyle(color: t.text, fontWeight: FontWeight.w700, fontSize: 13)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onOpenRun,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: t.accent,
                      foregroundColor: t.onAccent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    child: const Text('+ New Run', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onOpenRun,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: t.surface2,
                      foregroundColor: t.text,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    child: const Text('Details', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text('Quick Modes', style: TextStyle(color: t.text, fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.35,
          children: [
            _modeCard('🏃', 'Running', '42.6 km • mo', t),
            _modeCard('🚶', 'Walking', '18.2 km • mo', t),
            _modeCard('🚴', 'Cycling', '64.0 km • mo', t),
            _modeCard('🛼', 'Skating', '9.5 km • mo', t),
          ],
        ),
      ],
    );
  }

  Widget _modeCard(String emoji, String title, String sub, PulseTheme t) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 6),
          Text(title, style: TextStyle(color: t.text, fontWeight: FontWeight.w700, fontSize: 14)),
          Text(sub, style: TextStyle(color: t.muted, fontSize: 11)),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color bg, fg;
  _RingPainter({required this.progress, required this.bg, required this.fg});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 6;
    canvas.drawCircle(center, r, Paint()..color = bg..style = PaintingStyle.stroke..strokeWidth = 7);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()..color = fg..style = PaintingStyle.stroke..strokeWidth = 7..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress;
}
/// VIEW 2: Activity & Live GPS Placeholder
class _RunView extends StatelessWidget {
  final PulseTheme t;
  const _RunView({required this.t});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
      children: [
        Text('Activity Sheet', style: TextStyle(color: t.muted, fontSize: 12)),
        Text('Running', style: TextStyle(color: t.text, fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        Container(
          height: 190,
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: t.border),
          ),
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.map_rounded, color: t.accent, size: 36),
              const SizedBox(height: 6),
              Text('Live GPS Map', style: TextStyle(color: t.text, fontWeight: FontWeight.w700)),
              Text('flutter_map dark mode ready', style: TextStyle(color: t.muted, fontSize: 12)),
            ]),
          ),
        ),
      ],
    );
  }
}

/// VIEW 4: Music View
class _MusicView extends StatelessWidget {
  final PulseTheme t;
  const _MusicView({required this.t});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: t.border),
          ),
          child: Column(children: [
            Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(colors: [t.accent, t.accent2]),
              ),
              child: const Center(child: Icon(Icons.music_note_rounded, color: Colors.white, size: 54)),
            ),
            const SizedBox(height: 14),
            Text('Midnight Runner', style: TextStyle(color: t.text, fontSize: 18, fontWeight: FontWeight.w800)),
            Text('PulseSky Radio • 128 BPM', style: TextStyle(color: t.muted, fontSize: 12)),
          ]),
        ),
      ],
    );
  }
}
