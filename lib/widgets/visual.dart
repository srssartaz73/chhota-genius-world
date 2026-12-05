import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/question.dart';

Color hexColor(String h) => Color(int.parse('FF${h.replaceAll('#', '')}', radix: 16));

/// Draws any [Vis] (emoji, letter, colour, shape, clock, coin, traffic light,
/// object groups, tens-sticks) inside a square of [size].
class VisView extends StatelessWidget {
  final Vis vis;
  final double size;
  final Color textColor;
  const VisView(this.vis, {super.key, this.size = 90, this.textColor = const Color(0xFF4A148C)});

  @override
  Widget build(BuildContext context) {
    switch (vis.kind) {
      case VisKind.emoji:
        return SizedBox(
          width: size,
          height: size,
          child: Center(child: Text(vis.value, style: TextStyle(fontSize: size * .68, height: 1.1))),
        );
      case VisKind.sized:
        return SizedBox(
          width: size,
          height: size,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Text(vis.value, style: TextStyle(fontSize: size * .8 * vis.n, height: 1.1)),
          ),
        );
      case VisKind.text:
        return SizedBox(
          width: size,
          height: size,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: EdgeInsets.all(size * .06),
              child: Text(
                vis.value,
                style: TextStyle(
                  fontSize: size * .62,
                  fontWeight: FontWeight.w900,
                  color: textColor,
                  height: 1.15,
                ),
              ),
            ),
          ),
        );
      case VisKind.color:
        return Container(
          width: size * .8,
          height: size * .8,
          decoration: BoxDecoration(
            color: hexColor(vis.value),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))],
          ),
        );
      case VisKind.objects:
        final n = vis.n.toInt();
        final per = n <= 3 ? n : (n <= 6 ? 3 : 4);
        final cell = size / max(per, 1);
        return SizedBox(
          width: size,
          child: Wrap(
            alignment: WrapAlignment.center,
            children: List.generate(n, (_) => Text(vis.value, style: TextStyle(fontSize: cell * .7, height: 1.1))),
          ),
        );
      case VisKind.shape:
      case VisKind.clock:
      case VisKind.coin:
      case VisKind.signal:
      case VisKind.tens:
        final h = vis.kind == VisKind.tens ? size * 1.1 : size;
        return SizedBox(
          width: vis.kind == VisKind.tens ? size * 2.2 : size,
          height: h,
          child: CustomPaint(painter: _VisPainter(vis)),
        );
    }
  }
}

class _VisPainter extends CustomPainter {
  final Vis v;
  _VisPainter(this.v);

  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final ctr = Offset(w / 2, h / 2);
    final r = min(w, h) * .4;
    switch (v.kind) {
      case VisKind.shape:
        _shape(c, s, ctr, r);
        break;
      case VisKind.clock:
        final face = Paint()..color = Colors.white;
        c.drawCircle(ctr, r * 1.15, Paint()..color = const Color(0xFFFF7043));
        c.drawCircle(ctr, r, face);
        for (var i = 1; i <= 12; i++) {
          final a = i * pi / 6 - pi / 2;
          final tp = TextPainter(
            text: TextSpan(text: '$i', style: TextStyle(fontSize: r * .26, color: const Color(0xFF37474F), fontWeight: FontWeight.bold)),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(c, ctr + Offset(cos(a), sin(a)) * r * .78 - Offset(tp.width / 2, tp.height / 2));
        }
        final hand = Paint()
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF1565C0);
        final ha = v.n * pi / 6 - pi / 2;
        c.drawLine(ctr, ctr + Offset(cos(ha), sin(ha)) * r * .5, hand..strokeWidth = r * .1);
        c.drawLine(ctr, ctr + const Offset(0, -1) * r * .75, Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = r * .06
          ..color = const Color(0xFFE53935));
        c.drawCircle(ctr, r * .07, Paint()..color = const Color(0xFF37474F));
        break;
      case VisKind.coin:
        final rupees = v.n.toInt();
        final gold = rupees == 10 || rupees == 20;
        c.drawCircle(ctr, r * (0.8 + rupees.clamp(1, 20) / 60), Paint()..color = gold ? const Color(0xFFFFC107) : const Color(0xFFB0BEC5));
        c.drawCircle(
            ctr,
            r * (0.68 + rupees.clamp(1, 20) / 60),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3
              ..color = gold ? const Color(0xFFFF8F00) : const Color(0xFF78909C));
        final tp = TextPainter(
          text: TextSpan(text: '₹$rupees', style: TextStyle(fontSize: r * .7, fontWeight: FontWeight.w900, color: const Color(0xFF3E2723))),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(c, ctr - Offset(tp.width / 2, tp.height / 2));
        break;
      case VisKind.signal:
        final box = RRect.fromRectAndRadius(Rect.fromCenter(center: ctr, width: r * .9, height: r * 2.2), Radius.circular(r * .25));
        c.drawRRect(box, Paint()..color = const Color(0xFF263238));
        final colors = {'red': Colors.red, 'yellow': Colors.amber, 'green': Colors.green};
        var i = 0;
        for (final e in colors.entries) {
          final on = e.key == v.value;
          c.drawCircle(ctr + Offset(0, (i - 1) * r * .7), r * .28, Paint()..color = on ? e.value : e.value.withValues(alpha: .15));
          i++;
        }
        break;
      case VisKind.tens:
        final n = v.n.toInt();
        final tens = n ~/ 10, ones = n % 10;
        final cols = tens + (ones > 0 ? 1 : 0);
        final colW = w / max(cols, 1);
        final cell = min(colW * .6, h / 11);
        for (var t = 0; t < tens; t++) {
          for (var k = 0; k < 10; k++) {
            c.drawRRect(
                RRect.fromRectAndRadius(Rect.fromLTWH(t * colW + (colW - cell) / 2, k * cell * 1.05, cell, cell), const Radius.circular(3)),
                Paint()..color = const Color(0xFF43A047));
          }
        }
        for (var k = 0; k < ones; k++) {
          c.drawCircle(Offset(tens * colW + colW / 2, h - (k + .5) * cell * 1.05), cell * .45, Paint()..color = const Color(0xFFFF7043));
        }
        break;
      default:
    }
  }

  void _shape(Canvas c, Size s, Offset ctr, double r) {
    final p = Paint()..color = const Color(0xFF7E57C2);
    final path = Path();
    switch (v.value) {
      case 'circle':
        c.drawCircle(ctr, r, p..color = const Color(0xFFEF5350));
        return;
      case 'square':
        c.drawRect(Rect.fromCenter(center: ctr, width: r * 1.7, height: r * 1.7), p..color = const Color(0xFF42A5F5));
        return;
      case 'rectangle':
        c.drawRect(Rect.fromCenter(center: ctr, width: r * 2.1, height: r * 1.2), p..color = const Color(0xFF66BB6A));
        return;
      case 'oval':
        c.drawOval(Rect.fromCenter(center: ctr, width: r * 2.1, height: r * 1.3), p..color = const Color(0xFFFFA726));
        return;
      case 'triangle':
        path
          ..moveTo(ctr.dx, ctr.dy - r)
          ..lineTo(ctr.dx + r, ctr.dy + r * .8)
          ..lineTo(ctr.dx - r, ctr.dy + r * .8)
          ..close();
        p.color = const Color(0xFFFFCA28);
        break;
      case 'diamond':
        path
          ..moveTo(ctr.dx, ctr.dy - r)
          ..lineTo(ctr.dx + r * .75, ctr.dy)
          ..lineTo(ctr.dx, ctr.dy + r)
          ..lineTo(ctr.dx - r * .75, ctr.dy)
          ..close();
        p.color = const Color(0xFF26C6DA);
        break;
      case 'star':
        for (var i = 0; i < 10; i++) {
          final rr = i.isEven ? r : r * .45;
          final a = -pi / 2 + i * pi / 5;
          final pt = ctr + Offset(cos(a), sin(a)) * rr;
          i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
        }
        path.close();
        p.color = const Color(0xFFFFD600);
        break;
      case 'heart':
        path
          ..moveTo(ctr.dx, ctr.dy + r * .9)
          ..cubicTo(ctr.dx - r * 1.6, ctr.dy - r * .2, ctr.dx - r * .6, ctr.dy - r * 1.3, ctr.dx, ctr.dy - r * .4)
          ..cubicTo(ctr.dx + r * .6, ctr.dy - r * 1.3, ctr.dx + r * 1.6, ctr.dy - r * .2, ctr.dx, ctr.dy + r * .9);
        p.color = const Color(0xFFEC407A);
        break;
      case 'bar':
        final hh = s.height * .9 * v.n;
        final rect = Rect.fromLTWH(ctr.dx - r * .35, s.height - hh, r * .7, hh);
        c.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(r * .2)), p..color = const Color(0xFF8D6E63));
        // a happy face on top so it reads as a character
        c.drawCircle(Offset(ctr.dx, s.height - hh + r * .35), r * .3, Paint()..color = const Color(0xFFFFE0B2));
        return;
    }
    c.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _VisPainter o) => o.v != v;
}
