import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../services/audio_tts_service.dart';

enum ChikuMood { idle, happy, thinking, sleepy }

/// Chiku, the friendly baby elephant — drawn in vector so it is crisp on
/// every screen and needs no image files.
class Chiku extends StatefulWidget {
  final double size;
  final ChikuMood mood;
  const Chiku({super.key, this.size = 120, this.mood = ChikuMood.idle});

  @override
  State<Chiku> createState() => _ChikuState();
}

class _ChikuState extends State<Chiku> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ValueListenableBuilder<bool>(
        valueListenable: AudioTts.I.speaking,
        builder: (_, talking, _) => AnimatedBuilder(
          animation: _c,
          builder: (_, _) {
            final t = _c.value;
            final bob = widget.mood == ChikuMood.happy
                ? -(sin(t * pi * 4).abs()) * widget.size * 0.12
                : sin(t * 2 * pi) * widget.size * 0.02;
            return Transform.translate(
              offset: Offset(0, bob),
              child: SizedBox(
                width: widget.size,
                height: widget.size,
                child: CustomPaint(
                  painter: _ChikuPainter(
                    t: t,
                    mouthOpen: talking && widget.mood != ChikuMood.sleepy ? (sin(t * pi * 16) + 1) / 2 : 0,
                    mood: widget.mood,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ChikuPainter extends CustomPainter {
  final double t;
  final double mouthOpen;
  final ChikuMood mood;
  _ChikuPainter({required this.t, required this.mouthOpen, required this.mood});

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final body = Paint()..color = const Color(0xFF9DB7E0);
    final dark = Paint()..color = const Color(0xFF7C98C6);
    final pink = Paint()..color = const Color(0xFFF7B6C8);
    final white = Paint()..color = Colors.white;
    final ink = Paint()..color = const Color(0xFF2B2D42);
    final earFlap = sin(t * 2 * pi) * 0.04 * w;

    // shadow
    canvas.drawOval(Rect.fromCenter(center: Offset(w * .5, w * .95), width: w * .6, height: w * .08),
        Paint()..color = Colors.black.withValues(alpha: .12));
    // legs
    for (final x in [.36, .64]) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(w * (x - .08), w * .72, w * .16, w * .22), Radius.circular(w * .06)), dark);
    }
    // body
    canvas.drawOval(Rect.fromCenter(center: Offset(w * .5, w * .7), width: w * .62, height: w * .42), body);
    // ears
    for (final side in [-1, 1]) {
      final c = Offset(w * (.5 + side * .3) + side * earFlap, w * .38);
      canvas.drawOval(Rect.fromCenter(center: c, width: w * .34, height: w * .38), body);
      canvas.drawOval(Rect.fromCenter(center: c.translate(side * w * .02, 0), width: w * .22, height: w * .26), pink);
    }
    // head
    canvas.drawCircle(Offset(w * .5, w * .4), w * .25, body);
    // little tuft
    final tuft = Paint()
      ..color = const Color(0xFF5C7BB0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .02
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromCircle(center: Offset(w * .5, w * .15), radius: w * .05), pi, pi * .9, false, tuft);
    // trunk
    final swing = sin(t * 2 * pi) * .05 * w;
    final trunk = Path()
      ..moveTo(w * .44, w * .48)
      ..quadraticBezierTo(w * .42, w * .66, w * .36 + swing, w * .72)
      ..quadraticBezierTo(w * .32 + swing, w * .76, w * .36 + swing, w * .78)
      ..quadraticBezierTo(w * .44 + swing, w * .74, w * .56, w * .48)
      ..close();
    canvas.drawPath(trunk, body);
    // cheeks
    canvas.drawCircle(Offset(w * .34, w * .48), w * .04, pink..color = const Color(0xFFF59FB5));
    canvas.drawCircle(Offset(w * .66, w * .48), w * .04, pink);
    // eyes
    if (mood == ChikuMood.sleepy) {
      final lid = Paint()
        ..color = ink.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .02
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(Rect.fromCircle(center: Offset(w * .41, w * .38), radius: w * .04), .2, pi - .4, false, lid);
      canvas.drawArc(Rect.fromCircle(center: Offset(w * .59, w * .38), radius: w * .04), .2, pi - .4, false, lid);
    } else {
      final blink = (t > .93) ? .2 : 1.0;
      for (final x in [.41, .59]) {
        canvas.drawOval(Rect.fromCenter(center: Offset(w * x, w * .37), width: w * .09, height: w * .11 * blink), white);
        canvas.drawOval(Rect.fromCenter(center: Offset(w * x, w * .38), width: w * .055, height: w * .07 * blink), ink);
        canvas.drawCircle(Offset(w * (x + .012), w * .36), w * .012, white);
      }
    }
    // mouth
    final mo = mood == ChikuMood.happy ? 1.0 : mouthOpen;
    if (mo > .05) {
      canvas.drawOval(Rect.fromCenter(center: Offset(w * .5, w * .55), width: w * .1, height: w * .07 * mo + w * .02),
          Paint()..color = const Color(0xFFC2185B));
    } else {
      final smile = Paint()
        ..color = ink.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .015
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(Rect.fromCenter(center: Offset(w * .5, w * .52), width: w * .12, height: w * .06), .3, pi - .6, false, smile);
    }
    // sleepy Zzz
    if (mood == ChikuMood.sleepy) {
      final tp = TextPainter(
        text: TextSpan(text: 'z Z', style: TextStyle(fontSize: w * .14, color: Colors.white, fontWeight: FontWeight.bold)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(w * .72, w * (.08 - .05 * sin(t * 2 * pi))));
    }
  }

  @override
  bool shouldRepaint(covariant _ChikuPainter o) => true;
}
