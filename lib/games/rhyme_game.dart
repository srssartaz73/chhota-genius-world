import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/question.dart';
import '../widgets/common.dart';

/// Reward level every 5 stages — tap-to-animate rhymes. Each picture
/// dances and Chiku sings its line. Tap all pictures to finish.
class RhymeGame extends StatefulWidget {
  final RhymeQ q;
  final Future<void> Function(String line) sing;
  final VoidCallback onDone;
  const RhymeGame({super.key, required this.q, required this.sing, required this.onDone});
  @override
  State<RhymeGame> createState() => _RhymeGameState();
}

class _RhymeGameState extends State<RhymeGame> with SingleTickerProviderStateMixin {
  final Set<int> _sung = {};
  int? _active;
  bool _finished = false;
  late final AnimationController _dance = AnimationController(vsync: this, duration: const Duration(milliseconds: 500))..repeat(reverse: true);

  @override
  void dispose() {
    _dance.dispose();
    super.dispose();
  }

  int get _nextLine => List.generate(widget.q.lines.length, (i) => i).firstWhere((i) => !_sung.contains(i), orElse: () => -1);

  Future<void> _tap(int i) async {
    setState(() => _active = i);
    await widget.sing(widget.q.lines[i][0]);
    if (!mounted) return;
    setState(() {
      _sung.add(i);
      _active = null;
    });
    if (_sung.length == widget.q.lines.length && !_finished) {
      _finished = true;
      widget.onDone();
    }
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.q.lines.length;
    return LayoutBuilder(builder: (context, c) {
      final card = min((c.maxWidth - 40) / 2 - 20, (c.maxHeight - 20) / ((n + 1) ~/ 2) - 20).clamp(90.0, 220.0);
      return Center(
        child: Wrap(
          spacing: 20,
          runSpacing: 20,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < n; i++)
              AnimatedBuilder(
                animation: _dance,
                builder: (_, child) => Transform.rotate(
                  angle: _active == i ? (_dance.value - .5) * .35 : 0,
                  child: Transform.scale(scale: _active == i ? 1.12 : 1, child: child),
                ),
                child: GestureDetector(
                  onTap: () => _tap(i),
                  child: BubbleCard(
                    size: card,
                    glow: i == _nextLine,
                    color: _sung.contains(i) ? const Color(0xFFFFF9C4) : Colors.white,
                    child: Text(widget.q.lines[i][1], style: TextStyle(fontSize: card * .55)),
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }
}
