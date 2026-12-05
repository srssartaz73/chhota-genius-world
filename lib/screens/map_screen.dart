import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/phrases.dart';
import '../data/syllabus.dart';
import '../models/question.dart';
import '../services/audio_tts_service.dart';
import '../services/progress_service.dart';
import '../widgets/chiku.dart';
import '../widgets/common.dart';
import '../widgets/parent_gate.dart';
import 'level_screen.dart';
import 'parent_corner.dart';

/// The single magical adventure path. No menus, no subjects, no reading:
/// the child just taps the glowing stepping-stone.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with SingleTickerProviderStateMixin {
  static const rowH = 118.0;
  final pr = ProgressService.I;
  final audio = AudioTts.I;
  late final AnimationController _glow = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);
  final ScrollController _scroll = ScrollController();
  final Map<int, int> _wobble = {};

  static const mechIcon = {'pop': '🫧', 'listen': '👂', 'drag': '✋', 'trace': '✏️', 'rhyme': '🎵'};
  static const decor = {'nursery': ['🌼', '🌷', '🦋', '🍄'], 'lkg': ['🌳', '🌻', '🐞', '🌈'], 'ukg': ['🏰', '🎈', '⭐', '🚀']};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToCurrent();
      audio.say(Phrases(pr.langMode).mapWelcome());
    });
  }

  @override
  void dispose() {
    _glow.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToCurrent() {
    if (!_scroll.hasClients) return;
    final target = max(0.0, (pr.currentLevel - 2) * rowH);
    _scroll.animateTo(min(target, _scroll.position.maxScrollExtent), duration: const Duration(milliseconds: 900), curve: Curves.easeOutCubic);
  }

  double _x(int i) => .5 + .28 * sin(i * .85);

  Future<void> _open(Level lv) async {
    final cur = pr.currentLevel;
    if (lv.id > cur) {
      audio.sfx('boing');
      setState(() => _wobble[lv.id] = (_wobble[lv.id] ?? 0) + 1);
      audio.say(Phrases(pr.langMode).locked());
      return;
    }
    audio.sfx('sparkle');
    await audio.stopVoice();
    if (!mounted) return;
    await Navigator.of(context).push(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (_, _, _) => LevelScreen(level: lv),
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: ScaleTransition(scale: Tween(begin: .9, end: 1.0).animate(a), child: child)),
    ));
    if (!mounted) return;
    setState(() {});
    await Future.delayed(const Duration(milliseconds: 300));
    _scrollToCurrent();
    if (pr.currentLevel > cur) audio.say(Phrases(pr.langMode).tapGlowingStone());
  }

  void _openParent() async {
    await audio.stopVoice();
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ParentCorner()));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final levels = Syllabus.levels;
    final cur = pr.currentLevel;
    final stars = pr.stars;
    return Scaffold(
      body: SkyBackground(
        colors: const [Color(0xFF6DD5FA), Color(0xFFB2F7C1)],
        child: SafeArea(
          child: Stack(children: [
            LayoutBuilder(builder: (context, c) {
              final w = c.maxWidth;
              return ListView.builder(
                controller: _scroll,
                reverse: true, // level 1 at the bottom, path climbs upwards
                padding: const EdgeInsets.only(top: 140, bottom: 40),
                itemCount: levels.length,
                itemBuilder: (_, i) {
                  final lv = levels[i];
                  final x = _x(i) * w;
                  final nx = _x(i + 1) * w;
                  final done = lv.id < cur;
                  final isCur = lv.id == cur;
                  final d = decor[lv.stage]!;
                  return SizedBox(
                    height: rowH,
                    child: Stack(clipBehavior: Clip.none, children: [
                      // path segment to the next stone
                      if (i < levels.length - 1)
                        Positioned.fill(child: CustomPaint(painter: _PathPainter(Offset(x, rowH / 2), Offset(nx, -rowH / 2), done))),
                      // side decorations
                      Positioned(
                        left: (x > w / 2) ? 12 : null,
                        right: (x > w / 2) ? null : 12,
                        top: 20,
                        child: Opacity(opacity: .8, child: Text(d[i % d.length], style: const TextStyle(fontSize: 30))),
                      ),
                      Positioned(
                        left: x - 42,
                        top: rowH / 2 - 42,
                        child: GestureDetector(
                          onTap: () => _open(lv),
                          child: Wobble(
                            trigger: _wobble[lv.id] ?? 0,
                            child: AnimatedBuilder(
                              animation: _glow,
                              builder: (_, _) => _Stone(
                                lv: lv,
                                done: done,
                                current: isCur,
                                glow: isCur ? _glow.value : 0,
                                stars: stars[lv.id] ?? 0,
                                icon: mechIcon[lv.mechanic] ?? '⭐',
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (isCur)
                        Positioned(
                          left: x + (x > w / 2 ? -150 : 46),
                          top: rowH / 2 - 70,
                          child: IgnorePointer(child: Chiku(size: 100, mood: ChikuMood.idle)),
                        ),
                    ]),
                  );
                },
              );
            }),
            // Chiku helper (tap = instructions)
            Positioned(
              left: 6,
              bottom: 10,
              child: GestureDetector(
                onTap: () {
                  audio.sfx('giggle');
                  audio.say(Phrases(pr.langMode).tapGlowingStone());
                  _scrollToCurrent();
                },
                child: const Chiku(size: 84),
              ),
            ),
            Positioned(top: 0, right: 0, child: ParentGate(onUnlocked: _openParent)),
            const Watermark(),
          ]),
        ),
      ),
    );
  }
}

class _Stone extends StatelessWidget {
  final Level lv;
  final bool done, current;
  final double glow;
  final int stars;
  final String icon;
  const _Stone({required this.lv, required this.done, required this.current, required this.glow, required this.stars, required this.icon});

  @override
  Widget build(BuildContext context) {
    final locked = !done && !current;
    final base = lv.mechanic == 'rhyme'
        ? const Color(0xFFFF80AB)
        : {'nursery': const Color(0xFFFFB74D), 'lkg': const Color(0xFF4FC3F7), 'ukg': const Color(0xFFBA68C8)}[lv.stage]!;
    return SizedBox(
      width: 84,
      height: 84,
      child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
        Container(
          width: current ? 80 : 68,
          height: current ? 70 : 58,
          decoration: BoxDecoration(
            color: locked ? Colors.white.withValues(alpha: .45) : base,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: [
              if (current) BoxShadow(color: Colors.yellowAccent.withValues(alpha: .9), blurRadius: 18 + glow * 22, spreadRadius: 2 + glow * 8),
              const BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 4)),
            ],
          ),
          alignment: Alignment.center,
          child: Opacity(opacity: locked ? .35 : 1, child: Text(icon, style: TextStyle(fontSize: current ? 34 : 26))),
        ),
        if (done)
          Positioned(
            bottom: -6,
            child: Text('⭐' * stars.clamp(1, 3), style: const TextStyle(fontSize: 16)),
          ),
      ]),
    );
  }
}

class _PathPainter extends CustomPainter {
  final Offset a, b;
  final bool done;
  _PathPainter(this.a, this.b, this.done);
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = done ? const Color(0xFFFFF176) : Colors.white.withValues(alpha: .7)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    const dots = 7;
    for (var i = 1; i < dots; i++) {
      final t = i / dots;
      final pt = Offset.lerp(a, b, t)! + Offset(sin(t * pi) * 18, 0);
      c.drawCircle(pt, 5, p);
    }
  }

  @override
  bool shouldRepaint(covariant _PathPainter o) => o.a != a || o.b != b || o.done != done;
}
