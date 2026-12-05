import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/phrases.dart';
import '../services/audio_tts_service.dart';
import '../services/progress_service.dart';
import '../widgets/chiku.dart';
import '../widgets/common.dart';
import '../widgets/parent_gate.dart';
import 'map_screen.dart';
import 'parent_corner.dart';

/// Sleepy-Time guardrail: when today's limit is over, the world gently turns
/// into a night sky and Chiku yawns. No harsh popup, nothing to tap.
class SleepyScreen extends StatefulWidget {
  const SleepyScreen({super.key});
  @override
  State<SleepyScreen> createState() => _SleepyScreenState();
}

class _SleepyScreenState extends State<SleepyScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _tw = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  late final List<Offset> _stars = List.generate(60, (i) => Offset(Random(i).nextDouble(), Random(i * 7 + 1).nextDouble() * .7));
  bool _night = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 100), () => setState(() => _night = true));
    Future.delayed(const Duration(milliseconds: 1500), () async {
      await AudioTts.I.sfx('yawn');
      await AudioTts.I.say(Phrases(ProgressService.I.langMode).sleepy());
    });
  }

  @override
  void dispose() {
    _tw.dispose();
    super.dispose();
  }

  Future<void> _parent() async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ParentCorner()));
    if (!mounted) return;
    if (!ProgressService.I.timeUp) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const MapScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SkyBackground(
          colors: _night ? const [Color(0xFF0B1033), Color(0xFF2C3E7A)] : const [Color(0xFF6DD5FA), Color(0xFFB2F7C1)],
          child: Stack(children: [
            AnimatedBuilder(
              animation: _tw,
              builder: (_, _) => CustomPaint(size: Size.infinite, painter: _StarPainter(_stars, _tw.value, _night)),
            ),
            const Positioned(top: 60, right: 40, child: Text('🌙', style: TextStyle(fontSize: 80))),
            const Center(child: Chiku(size: 220, mood: ChikuMood.sleepy)),
            Positioned(top: 24, right: 0, child: ParentGate(onUnlocked: _parent)),
            const Watermark(),
          ]),
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  final List<Offset> stars;
  final double t;
  final bool on;
  _StarPainter(this.stars, this.t, this.on);
  @override
  void paint(Canvas c, Size s) {
    if (!on) return;
    for (var i = 0; i < stars.length; i++) {
      final a = (sin((t + i / stars.length) * 2 * pi) + 1) / 2;
      c.drawCircle(Offset(stars[i].dx * s.width, stars[i].dy * s.height), 1.5 + a * 1.5, Paint()..color = Colors.white.withValues(alpha: .3 + a * .7));
    }
  }

  @override
  bool shouldRepaint(covariant _StarPainter o) => true;
}
