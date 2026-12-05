import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/parent_corner.dart';
import 'screens/sleepy_screen.dart';
import 'screens/splash_screen.dart';
import 'services/progress_service.dart';

/// Chhota Genius World — offline learning adventure for Nursery, LKG & UKG.
/// Powered by srs.darkspace · A Sartaz Sir Initiative.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  await ProgressService.I.init();
  runApp(const ChhotaGeniusApp());
}

final navKey = GlobalKey<NavigatorState>();

class ChhotaGeniusApp extends StatefulWidget {
  const ChhotaGeniusApp({super.key});
  @override
  State<ChhotaGeniusApp> createState() => _ChhotaGeniusAppState();
}

class _ChhotaGeniusAppState extends State<ChhotaGeniusApp> with WidgetsBindingObserver {
  Timer? _ticker;
  bool _foreground = true;
  bool _sleeping = false;
  static const tick = 10;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = Timer.periodic(const Duration(seconds: tick), (_) => _onTick());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground) SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  /// Daily screen-time guardrail (default 20 min, parent-adjustable).
  void _onTick() {
    if (!_foreground || ParentCorner.open) return;
    final pr = ProgressService.I;
    pr.addSeconds(tick);
    if (pr.timeUp && !_sleeping) {
      _sleeping = true;
      navKey.currentState?.pushAndRemoveUntil(
        PageRouteBuilder(
          transitionDuration: const Duration(seconds: 2),
          pageBuilder: (_, _, _) => const SleepyScreen(),
          transitionsBuilder: (_, a, _, c) => FadeTransition(opacity: a, child: c),
        ),
        (_) => false,
      );
    } else if (!pr.timeUp) {
      _sleeping = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navKey,
      title: 'Chhota Genius World',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7E57C2)),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
