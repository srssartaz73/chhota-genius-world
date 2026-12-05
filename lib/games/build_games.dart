import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/question.dart';
import '../widgets/common.dart';

/// Mechanic 3a — Fruit-shop basket counting: drag exactly N things into
/// the basket while Chiku counts along.
class CountBasketGame extends StatefulWidget {
  final CountQ q;
  final void Function(int countSoFar) onCount;
  final VoidCallback onDone;
  const CountBasketGame({super.key, required this.q, required this.onCount, required this.onDone});
  @override
  State<CountBasketGame> createState() => _CountBasketGameState();
}

class _CountBasketGameState extends State<CountBasketGame> {
  late final int total = widget.q.count + min(3, max(1, widget.q.count ~/ 3));
  final Set<int> _in = {};
  late final List<Offset> _spots;

  @override
  void initState() {
    super.initState();
    final r = Random();
    final cols = total <= 8 ? 4 : (total <= 15 ? 5 : 6);
    _spots = List.generate(total, (i) {
      final row = i ~/ cols, col = i % cols;
      return Offset((col + .5) / cols + (r.nextDouble() - .5) * .04, row * 1.0 + (r.nextDouble() - .5) * .1);
    });
  }

  void _accept(int i) {
    if (_in.contains(i) || _in.length >= widget.q.count) return;
    setState(() => _in.add(i));
    widget.onCount(_in.length);
    if (_in.length == widget.q.count) {
      Future.delayed(const Duration(milliseconds: 900), widget.onDone);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final rows = (total / (total <= 8 ? 4 : (total <= 15 ? 5 : 6))).ceil();
      final item = min(c.maxWidth / 7, c.maxHeight * .45 / max(rows, 1)).clamp(34.0, 80.0);
      return Column(
        children: [
          SizedBox(
            height: c.maxHeight * .55,
            child: Stack(children: [
              for (var i = 0; i < total; i++)
                if (!_in.contains(i))
                  Positioned(
                    left: _spots[i].dx * c.maxWidth - item / 2,
                    top: _spots[i].dy * item * 1.15 + 8,
                    child: PopIn(
                      delayMs: i * 40,
                      child: Draggable<int>(
                        data: i,
                        feedback: Material(color: Colors.transparent, child: Text(widget.q.emoji, style: TextStyle(fontSize: item * 1.1))),
                        childWhenDragging: const SizedBox.shrink(),
                        child: GestureDetector(
                          onTap: () => _accept(i), // tiny hands: a tap also drops it in
                          child: Text(widget.q.emoji, style: TextStyle(fontSize: item * .85)),
                        ),
                      ),
                    ),
                  ),
            ]),
          ),
          Expanded(
            child: DragTarget<int>(
              onAcceptWithDetails: (d) => _accept(d.data),
              builder: (_, cand, _) => AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFD7A86E),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18), bottom: Radius.circular(60)),
                  border: Border.all(color: cand.isNotEmpty ? Colors.yellow : const Color(0xFF8D6E63), width: cand.isNotEmpty ? 8 : 5),
                ),
                child: Stack(alignment: Alignment.center, children: [
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [for (final _ in _in) Text(widget.q.emoji, style: TextStyle(fontSize: item * .55))],
                  ),
                  Positioned(
                    right: 14,
                    top: 6,
                    child: Text('${_in.length}', style: TextStyle(fontSize: item * .8, fontWeight: FontWeight.w900, color: Colors.white)),
                  ),
                ]),
              ),
            ),
          ),
        ],
      );
    });
  }
}

/// Mechanic 3b — Word Train builder (C-A-T, क-म-ल): drag letters onto the
/// train coaches in order.
class WordBuildGame extends StatefulWidget {
  final WordQ q;
  final void Function(String piece, bool ok, String expected) onPiece;
  final VoidCallback onDone;
  const WordBuildGame({super.key, required this.q, required this.onPiece, required this.onDone});
  @override
  State<WordBuildGame> createState() => _WordBuildGameState();
}

class _WordBuildGameState extends State<WordBuildGame> {
  late final List<String?> _slots = List.filled(widget.q.pieces.length, null);
  final Set<int> _used = {};
  final Map<int, int> _wobble = {};

  int get _next => _slots.indexWhere((s) => s == null);

  void _drop(int tileIdx, int slot) {
    if (_slots[slot] != null) return;
    final piece = widget.q.tiles[tileIdx];
    final want = widget.q.pieces[slot];
    final ok = piece == want;
    widget.onPiece(piece, ok, want);
    setState(() {
      if (ok) {
        _slots[slot] = piece;
        _used.add(tileIdx);
      } else {
        _wobble[tileIdx] = (_wobble[tileIdx] ?? 0) + 1;
      }
    });
    if (ok && _next == -1) Future.delayed(const Duration(milliseconds: 600), widget.onDone);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final n = widget.q.pieces.length;
      final coach = min((c.maxWidth - 60) / (n + 1), c.maxHeight * .22).clamp(54.0, 120.0);
      final tile = min((c.maxWidth - 40) / widget.q.tiles.length - 10, c.maxHeight * .18).clamp(50.0, 100.0);
      final txt = const Color(0xFF4A148C);
      return Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(widget.q.emoji, style: TextStyle(fontSize: min(c.maxHeight * .2, 130))),
          FittedBox(
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('🚂', style: TextStyle(fontSize: coach * .9)),
              for (var s = 0; s < n; s++)
                DragTarget<int>(
                  onAcceptWithDetails: (d) => _drop(d.data, s),
                  builder: (_, cand, _) => Container(
                    width: coach,
                    height: coach,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _slots[s] != null ? const Color(0xFF81D4FA) : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: s == _next ? Colors.orange : Colors.blueGrey.shade200, width: s == _next ? 5 : 3),
                    ),
                    child: Text(_slots[s] ?? '', style: TextStyle(fontSize: coach * .55, fontWeight: FontWeight.w900, color: txt)),
                  ),
                ),
            ]),
          ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              for (var i = 0; i < widget.q.tiles.length; i++)
                if (_used.contains(i))
                  SizedBox(width: tile, height: tile)
                else
                  Wobble(
                    trigger: _wobble[i] ?? 0,
                    child: Draggable<int>(
                      data: i,
                      feedback: Material(
                        color: Colors.transparent,
                        child: BubbleCard(size: tile * 1.1, color: const Color(0xFFFFF59D), child: Text(widget.q.tiles[i], style: TextStyle(fontSize: tile * .55, fontWeight: FontWeight.w900, color: txt))),
                      ),
                      childWhenDragging: SizedBox(width: tile, height: tile),
                      child: GestureDetector(
                        onTap: () {
                          final nx = _next;
                          if (nx >= 0) _drop(i, nx);
                        },
                        child: BubbleCard(size: tile, color: const Color(0xFFFFF59D), child: Text(widget.q.tiles[i], style: TextStyle(fontSize: tile * .55, fontWeight: FontWeight.w900, color: txt))),
                      ),
                    ),
                  ),
            ],
          ),
        ],
      );
    });
  }
}
