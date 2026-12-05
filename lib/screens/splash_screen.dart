import 'package:material_ui/material_ui.dart';

import '../data/syllabus.dart';
import '../services/audio_tts_service.dart';
import '../services/progress_service.dart';
import '../widgets/chiku.dart';
import '../widgets/common.dart';
import 'map_screen.dart';
import 'sleepy_screen.dart';

/// 2-second branded splash while the syllabus and voice engine load.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final minWait = Future.delayed(const Duration(seconds: 2));
    await Syllabus.load();
    try {
      await AudioTts.I.init();
    } catch (_) {}
    await minWait;
    if (!mounted) return;
    AudioTts.I.sfx('sparkle');
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (_, _, _) => ProgressService.I.timeUp ? const SleepyScreen() : const MapScreen(),
      transitionsBuilder: (_, a, _, c) => FadeTransition(opacity: a, child: c),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SkyBackground(
        colors: const [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const PopIn(child: Chiku(size: 190, mood: ChikuMood.happy)),
            const SizedBox(height: 14),
            PopIn(
              delayMs: 250,
              child: const Text(
                'Chhota Genius World',
                style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: .5),
              ),
            ),
            const SizedBox(height: 26),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1200),
              builder: (_, v, c) => Opacity(opacity: v, child: c),
              child: const Column(children: [
                Text('Powered by srs.darkspace', style: TextStyle(color: Colors.white70, fontSize: 15)),
                SizedBox(height: 4),
                Text('A Sartaz Sir Initiative', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
