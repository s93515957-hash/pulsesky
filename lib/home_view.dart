import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'theme.dart';

/// VIEW 1: Home Dashboard + Daily Goal Radial Petal Wheel
class HomeView extends StatefulWidget {
  final PulseTheme t;
  final VoidCallback onOpenRun;
  const HomeView({super.key, required this.t, required this.onOpenRun});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  double _dailyGoalKm = 5.0;
  final double _completedKm = 3.2;

  void _openGoalWheel() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _RadialGoalSheet(
        t: widget.t,
        initialGoal: _dailyGoalKm,
        onSave: (newGoal) => setState(() => _dailyGoalKm = newGoal),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final progress = (_completedKm / _dailyGoalKm).clamp(0.0, 1.0);
    final pct = (progress * 100).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 104),
      children: [
        Text('Today • Ready to move?', style: TextStyle(color: t.muted, fontSize: 13)),
        const SizedBox(height: 2),
        Text("Let's beat your pace", style: TextStyle(color: t.text, fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),

        // Daily Hero Summary Card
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: _openGoalWheel,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: t.accentSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Daily Goal', style: TextStyle(color: t.accent, fontSize: 11, fontWeight: FontWeight.w700)),
                              const SizedBox(width: 4),
                              Icon(Icons.tune_rounded, size: 12, color: t.accent),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      RichText(
                        text: TextSpan(children: [
                          TextSpan(
                            text: _completedKm.toStringAsFixed(1),
                            style: TextStyle(color: t.text, fontSize: 34, fontWeight: FontWeight.w800),
                          ),
                          TextSpan(
                            text: ' / ${_dailyGoalKm.toStringAsFixed(1)} km',
                            style: TextStyle(color: t.muted, fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 4),
                      Text('184 kcal • 5\'42" avg pace', style: TextStyle(color: t.muted, fontSize: 12)),
                    ],
                  ),
                  GestureDetector(
                    onTap: _openGoalWheel,
                    child: SizedBox(
                      width: 74,
                      height: 74,
                      child: CustomPaint(
                        painter: _GoalRingPainter(progress: progress, bg: t.surface2, fg: t.accent),
                        child: Center(
                          child: Text('$pct%', style: TextStyle(color: t.text, fontWeight: FontWeight.w800, fontSize: 14)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: widget.onOpenRun,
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
                    onPressed: _openGoalWheel,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: t.surface2,
                      foregroundColor: t.text,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    child: const Text('Set Goal', style: TextStyle(fontWeight: FontWeight.w700)),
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
    return GestureDetector(
      onTap: widget.onOpenRun,
      child: Container(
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
      ),
    );
  }
}

class _GoalRingPainter extends CustomPainter {
  final double progress;
  final Color bg, fg;
  _GoalRingPainter({required this.progress, required this.bg, required this.fg});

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
  bool shouldRepaint(covariant _GoalRingPainter old) => old.progress != progress;
}

/// Interactive Radial Petal Wheel Modal for Daily Goal
class _RadialGoalSheet extends StatefulWidget {
  final PulseTheme t;
  final double initialGoal;
  final ValueChanged<double> onSave;
  const _RadialGoalSheet({required this.t, required this.initialGoal, required this.onSave});

  @override
  State<_RadialGoalSheet> createState() => _RadialGoalSheetState();
}

class _RadialGoalSheetState extends State<_RadialGoalSheet> {
  final List<double> _presets = const [2, 3, 5, 7.5, 10, 12, 15, 21];
  late double _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialGoal;
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: t.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: t.border, borderRadius: BorderRadius.circular(99)),
          ),
          const SizedBox(height: 16),
          Text('Daily Goal Wheel', style: TextStyle(color: t.text, fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('Tap a petal to lock today’s target', style: TextStyle(color: t.muted, fontSize: 12)),
          const SizedBox(height: 20),

          // Radial Petal Wheel
          SizedBox(
            width: 240,
            height: 240,
            child: Stack(
              alignment: Alignment.center,
              children: [
                ...List.generate(_presets.length, (i) {
                  final angle = (2 * math.pi / _presets.length) * i - math.pi / 2;
                  const radius = 84.0;
                  final val = _presets[i];
                  final active = val == _selected;
                  return Transform.translate(
                    offset: Offset(math.cos(angle) * radius, math.sin(angle) * radius),
                    child: GestureDetector(
                      onTap: () => setState(() => _selected = val),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: active ? 58 : 48,
                        height: active ? 58 : 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: active ? t.accent : t.surface2,
                          border: Border.all(color: active ? t.accent2 : t.border, width: 1.5),
                        ),
                        child: Center(
                          child: Text(
                            val % 1 == 0 ? val.toInt().toString() : val.toString(),
                            style: TextStyle(
                              color: active ? t.onAccent : t.text,
                              fontWeight: FontWeight.w800,
                              fontSize: active ? 15 : 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                // Center Hub
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.bg,
                    border: Border.all(color: t.accent, width: 2),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _selected % 1 == 0 ? _selected.toInt().toString() : _selected.toString(),
                        style: TextStyle(color: t.text, fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                      Text('km', style: TextStyle(color: t.muted, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                widget.onSave(_selected);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: t.accent,
                foregroundColor: t.onAccent,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Save Daily Goal', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }
}
