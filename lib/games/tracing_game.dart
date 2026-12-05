import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../models/question.dart';

/// Mechanic 2 — Rainbow Magic Tracing Canvas.
///
/// Stroke validation works for ANY glyph (A–Z, a–z, अ–ज्ञ, 1–100): the
/// target is rendered off-screen into an ink mask on a 44×44 grid. The
/// child's rainbow strokes must cover ≥70% of the ink cells while staying
/// mostly (≥65%) on the letter. No timers, no failure — just gentle help.
class TracingGame extends StatefulWidget {
  final TraceQ q;
  final VoidCallback onDone;
  final VoidCallback onOffPath;
  final VoidCallback onNeedMore;
  const TracingGame({super.key, required this.q, required this.onDone, required this.onOffPath, required this.onNeedMore});

  @override
  State<TracingGame> createState() => _TracingGameState();
}

class _TracingGameState extends State<TracingGame> with SingleTickerProviderStateMixin {
  static const grid = 44;
  final List<List<Offset>> _strokes = [];
  Set<int> _ink = {};
  Offset? _start;
  double _maskSize = 0;
  bool _done = false;
  int _lifts = 0;
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  TextStyle _style(double s) => TextStyle(
        fontSize: s * (widget.q.glyph.length > 1 ? .55 : (widget.q.devanagari ? .62 : .78)),
        fontWeight: FontWeight.w800,
        height: 1.0,
        color: Colors.black,
      );

  TextPainter _painter(double s, TextStyle st) =>
      TextPainter(text: TextSpan(text: widget.q.glyph, style: st), textDirection: TextDirection.ltr, textAlign: TextAlign.center)..layout(maxWidth: s);

  Offset _glyphOffset(double s, TextPainter tp) => Offset((s - tp.width) / 2, (s - tp.height) / 2);

  Future<void> _buildMask(double s) async {
    _maskSize = s;
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    final tp = _painter(s, _style(s));
    tp.paint(canvas, _glyphOffset(s, tp));
    final img = await rec.endRecording().toImage(s.ceil(), s.ceil());
    final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (data == null || !mounted) return;
    final w = img.width;
    final cell = s / grid;
    final ink = <int>{};
    Offset? start;
    for (var gy = 0; gy < grid; gy++) {
      for (var gx = 0; gx < grid; gx++) {
        var hit = false;
        // sample 3×3 points inside the cell for robustness
        for (final fy in const [.25, .5, .75]) {
          for (final fx in const [.25, .5, .75]) {
            final px = ((gx + fx) * cell).floor().clamp(0, w - 1);
            final py = ((gy + fy) * cell).floor().clamp(0, img.height - 1);
            if (data.getUint8((py * w + px) * 4 + 3) > 60) hit = true;
          }
        }
        if (hit) {
          ink.add(gy * grid + gx);
          start ??= Offset((gx + .5) * cell, (gy + .5) * cell);
        }
      }
    }
    setState(() {
      _ink = ink;
      _start = start;
    });
  }

  void _evaluate(double s) {
    if (_ink.isEmpty || _done) return;
    final cell = s / grid;
    final reach = max(1, (s / 13 / 2 / cell).ceil());
    final covered = <int>{};
    var pts = 0, off = 0;
    for (final st in _strokes) {
      for (final p in st) {
        pts++;
        final gx = (p.dx / cell).floor(), gy = (p.dy / cell).floor();
        var near = false;
        for (var dy = -reach - 1; dy <= reach + 1; dy++) {
          for (var dx = -reach - 1; dx <= reach + 1; dx++) {
            final x = gx + dx, y = gy + dy;
            if (x < 0 || y < 0 || x >= grid || y >= grid) continue;
            final id = y * grid + x;
            if (_ink.contains(id)) {
              near = true;
              if (dx.abs() <= reach && dy.abs() <= reach) covered.add(id);
            }
          }
        }
        if (!near) off++;
      }
    }
    if (pts == 0) return;
    final coverage = covered.length / _ink.length;
    final offRatio = off / pts;
    if (offRatio > .35 && pts > 25) {
      setState(_strokes.clear);
      widget.onOffPath();
      return;
    }
    if (coverage >= .70) {
      setState(() => _done = true);
      widget.onDone();
    } else {
      _lifts++;
      if (_lifts % 3 == 0) widget.onNeedMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final s = min(c.maxWidth - 24, c.maxHeight - 24).clamp(160.0, 560.0);
      if (_maskSize != s) {
        _maskSize = s;
        WidgetsBinding.instance.addPostFrameCallback((_) => _buildMask(s));
      }
      return Center(
        child: Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .85),
            borderRadius: BorderRadius.circular(32),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: GestureDetector(
              onPanStart: (d) {
                if (_done) return;
                setState(() => _strokes.add([d.localPosition]));
              },
              onPanUpdate: (d) {
                if (_done || _strokes.isEmpty) return;
                setState(() => _strokes.last.add(d.localPosition));
              },
              onPanEnd: (_) => _evaluate(s),
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (_, _) => CustomPaint(
                  size: Size(s, s),
                  painter: _TracePainter(
                    guide: _painter(s, _style(s).copyWith(color: _done ? const Color(0xFFFFC107) : const Color(0x33673AB7))),
                    outline: _painter(
                        s,
                        _style(s).copyWith(
                            foreground: Paint()
                              ..style = PaintingStyle.stroke
                              ..strokeWidth = 3
                              ..color = const Color(0x889575CD))),
                    offset: _glyphOffset(s, _painter(s, _style(s))),
                    strokes: _strokes,
                    width: s / 13,
                    start: _done ? null : _start,
                    pulse: _pulse.value,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _TracePainter extends CustomPainter {
  final TextPainter guide, outline;
  final Offset offset;
  final List<List<Offset>> strokes;
  final double width;
  final Offset? start;
  final double pulse;
  _TracePainter({required this.guide, required this.outline, required this.offset, required this.strokes, required this.width, required this.start, required this.pulse});

  static const rainbow = [Colors.red, Colors.orange, Colors.yellow, Colors.green, Colors.blue, Colors.indigo, Colors.purple];

  @override
  void paint(Canvas c, Size s) {
    guide.paint(c, offset);
    outline.paint(c, offset);
    var k = 0;
    for (final st in strokes) {
      for (var i = 1; i < st.length; i++) {
        c.drawLine(
          st[i - 1],
          st[i],
          Paint()
            ..color = rainbow[(k ~/ 4) % rainbow.length]
            ..strokeWidth = width
            ..strokeCap = StrokeCap.round,
        );
        k++;
      }
      if (st.length == 1) c.drawCircle(st.first, width / 2, Paint()..color = rainbow[0]);
    }
    if (start != null && strokes.isEmpty) {
      c.drawCircle(start!, width * (.6 + pulse * .4), Paint()..color = const Color(0xAAFF9800));
      final tp = TextPainter(text: TextSpan(text: '⭐', style: TextStyle(fontSize: width * 1.1)), textDirection: TextDirection.ltr)..layout();
      tp.paint(c, start! - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
