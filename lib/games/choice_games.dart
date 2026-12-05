import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/question.dart';
import '../widgets/common.dart';
import '../widgets/visual.dart';

/// Returns true when the picked option was right.
typedef OnPick = bool Function(int index);

/// The big picture strip above a question ("🍎🍎 + 🍎 = ?", "4 5 ? 7").
/// Any '?' tile can become a drop slot.
class StageStrip extends StatelessWidget {
  final List<Vis> stage;
  final double cell;
  final Widget Function(double size)? slotBuilder;
  const StageStrip({super.key, required this.stage, required this.cell, this.slotBuilder});

  @override
  Widget build(BuildContext context) {
    if (stage.isEmpty) return const SizedBox.shrink();
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .75), borderRadius: BorderRadius.circular(28)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final v in stage)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: (v.kind == VisKind.text && v.value == '?' && slotBuilder != null)
                    ? slotBuilder!(cell)
                    : VisView(v, size: v.kind == VisKind.text && v.value.length == 1 && '+−=?<>'.contains(v.value) ? cell * .7 : cell),
              ),
          ],
        ),
      ),
    );
  }
}

/// Mechanic 4 — Tap & Speak / Listen-and-Match: Chiku says something, the
/// child taps the matching big picture card.
class ListenMatchGame extends StatefulWidget {
  final ChoiceQ q;
  final OnPick onPick;
  const ListenMatchGame({super.key, required this.q, required this.onPick});
  @override
  State<ListenMatchGame> createState() => _ListenMatchGameState();
}

class _ListenMatchGameState extends State<ListenMatchGame> {
  final Map<int, int> _wobble = {};
  int? _right;

  void _tap(int i) {
    if (_right != null) return;
    final ok = widget.onPick(i);
    setState(() {
      if (ok) {
        _right = i;
      } else {
        _wobble[i] = (_wobble[i] ?? 0) + 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final n = widget.q.options.length;
      final hasStage = widget.q.stage.isNotEmpty;
      final card = min((c.maxWidth - 40) / min(n, 3) - 16, (c.maxHeight * (hasStage ? .42 : .6)) / (n > 3 ? 2 : 1) - 16).clamp(80.0, 210.0);
      return Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          if (hasStage) StageStrip(stage: widget.q.stage, cell: min(card * .8, 120)),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 16,
            children: [
              for (var i = 0; i < n; i++)
                PopIn(
                  delayMs: i * 120,
                  child: Wobble(
                    trigger: _wobble[i] ?? 0,
                    child: GestureDetector(
                      onTap: () => _tap(i),
                      child: AnimatedScale(
                        scale: _right == i ? 1.15 : (_right != null ? .85 : 1),
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.elasticOut,
                        child: AnimatedOpacity(
                          opacity: _right != null && _right != i ? .35 : 1,
                          duration: const Duration(milliseconds: 300),
                          child: BubbleCard(
                            size: card,
                            glow: _right == i,
                            child: VisView(widget.q.options[i], size: card * .85),
                          ),
                        ),
                      ),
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

/// Mechanic 3 — Drag-and-Drop: drag the right tile into the glowing slot
/// (missing numbers train, before/after/between, + and −, matra joining,
/// capital→small, skip counting).
class DragAnswerGame extends StatefulWidget {
  final ChoiceQ q;
  final OnPick onPick;
  const DragAnswerGame({super.key, required this.q, required this.onPick});
  @override
  State<DragAnswerGame> createState() => _DragAnswerGameState();
}

class _DragAnswerGameState extends State<DragAnswerGame> with SingleTickerProviderStateMixin {
  final Map<int, int> _wobble = {};
  int? _placed;
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _drop(int i) {
    if (_placed != null) return;
    final ok = widget.onPick(i);
    setState(() {
      if (ok) {
        _placed = i;
      } else {
        _wobble[i] = (_wobble[i] ?? 0) + 1;
      }
    });
  }

  Widget _tile(int i, double s, {bool ghost = false}) => Opacity(
        opacity: ghost ? .3 : 1,
        child: BubbleCard(size: s, color: const Color(0xFFFFF59D), child: VisView(widget.q.options[i], size: s * .85)),
      );

  Widget _slot(double s) => DragTarget<int>(
        onWillAcceptWithDetails: (_) => _placed == null,
        onAcceptWithDetails: (d) => _drop(d.data),
        builder: (_, cand, _) => AnimatedBuilder(
          animation: _pulse,
          builder: (_, _) => Container(
            width: s,
            height: s,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _placed != null ? const Color(0xFFC8E6C9) : Colors.white,
              borderRadius: BorderRadius.circular(s * .25),
              border: Border.all(
                color: cand.isNotEmpty ? Colors.orange : Color.lerp(Colors.amber, Colors.deepOrange, _pulse.value)!,
                width: 4 + _pulse.value * 3,
              ),
            ),
            child: _placed != null ? VisView(widget.q.options[_placed!], size: s * .85) : Text('?', style: TextStyle(fontSize: s * .5, color: Colors.orange, fontWeight: FontWeight.w900)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final q = widget.q;
    final hasSlotInStage = q.stage.any((v) => v.kind == VisKind.text && v.value == '?');
    return LayoutBuilder(builder: (context, c) {
      final tile = min((c.maxWidth - 40) / q.options.length - 16, c.maxHeight * .26).clamp(70.0, 150.0);
      final cell = min(c.maxWidth / max(q.stage.length, 1) - 10, c.maxHeight * .24).clamp(50.0, 130.0);
      return Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          if (q.stage.isNotEmpty) StageStrip(stage: q.stage, cell: cell, slotBuilder: hasSlotInStage ? _slot : null),
          if (!hasSlotInStage) _slot(tile * 1.2),
          Wrap(
            spacing: 18,
            runSpacing: 14,
            alignment: WrapAlignment.center,
            children: [
              for (var i = 0; i < q.options.length; i++)
                if (_placed == i)
                  SizedBox(width: tile, height: tile)
                else
                  Wobble(
                    trigger: _wobble[i] ?? 0,
                    child: Draggable<int>(
                      data: i,
                      feedback: Material(color: Colors.transparent, child: _tile(i, tile * 1.1)),
                      childWhenDragging: _tile(i, tile, ghost: true),
                      child: GestureDetector(onTap: () => widget.onPick(-1 - i), child: _tile(i, tile)),
                    ),
                  ),
            ],
          ),
        ],
      );
    });
  }
}
