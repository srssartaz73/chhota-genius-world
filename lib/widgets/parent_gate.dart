import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// A tiny, almost invisible corner icon. Opening it needs a 3-second
/// long-press AND a grown-up maths lock ("9 + 7 = ?").
class ParentGate extends StatefulWidget {
  final VoidCallback onUnlocked;
  const ParentGate({super.key, required this.onUnlocked});
  @override
  State<ParentGate> createState() => _ParentGateState();
}

class _ParentGateState extends State<ParentGate> with SingleTickerProviderStateMixin {
  late final AnimationController _hold = AnimationController(vsync: this, duration: const Duration(seconds: 3))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        _hold.reset();
        _askMath();
      }
    });

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  Future<void> _askMath() async {
    final ok = await showDialog<bool>(context: context, barrierDismissible: true, builder: (_) => const MathLockDialog());
    if (ok == true) widget.onUnlocked();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _hold.forward(from: 0),
      onPointerUp: (_) => _hold.reset(),
      onPointerCancel: (_) => _hold.reset(),
      child: SizedBox(
        width: 44,
        height: 44,
        child: AnimatedBuilder(
          animation: _hold,
          builder: (_, _) => Stack(alignment: Alignment.center, children: [
            if (_hold.value > 0)
              CircularProgressIndicator(value: _hold.value, strokeWidth: 3, color: Colors.white70),
            Icon(Icons.settings, size: 16, color: Colors.white.withValues(alpha: .22 + _hold.value * .6)),
          ]),
        ),
      ),
    );
  }
}

class MathLockDialog extends StatefulWidget {
  const MathLockDialog({super.key});
  @override
  State<MathLockDialog> createState() => _MathLockDialogState();
}

class _MathLockDialogState extends State<MathLockDialog> {
  final _r = Random();
  late int a, b;
  String entry = '';
  bool wrong = false;

  @override
  void initState() {
    super.initState();
    _newSum();
  }

  void _newSum() {
    a = 6 + _r.nextInt(9);
    b = 5 + _r.nextInt(9);
    entry = '';
  }

  void _key(String k) {
    setState(() {
      wrong = false;
      if (k == '⌫') {
        if (entry.isNotEmpty) entry = entry.substring(0, entry.length - 1);
      } else if (entry.length < 3) {
        entry += k;
      }
    });
    if (entry.length >= '${a + b}'.length) {
      if (int.tryParse(entry) == a + b) {
        Navigator.of(context).pop(true);
      } else {
        setState(() {
          wrong = true;
          _newSum();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Grown-ups only'),
      content: SizedBox(
        width: 280,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('$a + $b = ?', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(entry.isEmpty ? ' ' : entry, style: const TextStyle(fontSize: 26)),
          if (wrong) const Text('Not quite — here is a new one.', style: TextStyle(color: Colors.orange)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
            for (final k in ['1', '2', '3', '4', '5', '6', '7', '8', '9', '⌫', '0'])
              SizedBox(width: 64, height: 48, child: OutlinedButton(onPressed: () => _key(k), child: Text(k, style: const TextStyle(fontSize: 20)))),
          ]),
        ]),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel'))],
    );
  }
}
