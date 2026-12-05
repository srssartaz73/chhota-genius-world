import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Ultra-subtle, non-clickable brand line at the bottom-centre.
class Watermark extends StatelessWidget {
  const Watermark({super.key});
  @override
  Widget build(BuildContext context) => const IgnorePointer(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: Text(
              'srs.darkspace',
              style: TextStyle(fontSize: 9, color: Color(0x40FFFFFF), letterSpacing: 1.2),
            ),
          ),
        ),
      );
}

/// Soft dreamy sky used behind every level.
class SkyBackground extends StatelessWidget {
  final List<Color> colors;
  final Widget child;
  const SkyBackground({super.key, required this.child, this.colors = const [Color(0xFF7FD6FF), Color(0xFFB9F3C9)]});
  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(seconds: 2),
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors)),
        child: child,
      );
}

/// Gently wobbles its child whenever [trigger] changes (used for wrong taps —
/// never a red cross or buzzer).
class Wobble extends StatefulWidget {
  final int trigger;
  final Widget child;
  const Wobble({super.key, required this.trigger, required this.child});
  @override
  State<Wobble> createState() => _WobbleState();
}

class _WobbleState extends State<Wobble> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
  @override
  void didUpdateWidget(covariant Wobble old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, child) => Transform.rotate(
          angle: sin(_c.value * pi * 6) * .12 * (1 - _c.value),
          child: child,
        ),
        child: widget.child,
      );
}

/// Bouncy "pop-in" for newly shown things.
class PopIn extends StatelessWidget {
  final Widget child;
  final int delayMs;
  const PopIn({super.key, required this.child, this.delayMs = 0});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 500 + delayMs),
        curve: Interval(delayMs / (500 + delayMs), 1, curve: Curves.elasticOut),
        builder: (_, v, c) => Transform.scale(scale: v, child: c),
        child: child,
      );
}

/// Falling confetti + stars, used on rewards.
class Confetti extends StatefulWidget {
  const Confetti({super.key});
  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 3))..forward();
  final _r = Random();
  late final List<List<double>> _bits = List.generate(70, (_) => [_r.nextDouble(), _r.nextDouble() * .6, _r.nextDouble(), _r.nextDouble()]);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) => CustomPaint(size: Size.infinite, painter: _ConfettiPainter(_c.value, _bits)),
        ),
      );
}

class _ConfettiPainter extends CustomPainter {
  final double t;
  final List<List<double>> bits;
  _ConfettiPainter(this.t, this.bits);
  static const cols = [Colors.pink, Colors.amber, Colors.lightBlue, Colors.lightGreen, Colors.purple, Colors.orange];
  @override
  void paint(Canvas c, Size s) {
    for (var i = 0; i < bits.length; i++) {
      final b = bits[i];
      final y = (-0.1 - b[1] + t * 1.6) * s.height;
      final x = b[0] * s.width + sin(t * 10 + i) * 20;
      c.save();
      c.translate(x, y);
      c.rotate(t * 8 * b[2]);
      c.drawRect(const Rect.fromLTWH(-5, -8, 10, 16), Paint()..color = cols[i % cols.length]);
      c.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter o) => true;
}

/// A big round friendly card that holds an option.
class BubbleCard extends StatelessWidget {
  final Widget child;
  final double size;
  final Color color;
  final bool glow;
  const BubbleCard({super.key, required this.child, this.size = 120, this.color = Colors.white, this.glow = false});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(size * .28),
          boxShadow: [
            BoxShadow(color: glow ? Colors.yellowAccent : Colors.black26, blurRadius: glow ? 24 : 8, spreadRadius: glow ? 4 : 0, offset: const Offset(0, 4)),
          ],
        ),
        child: child,
      );
}
