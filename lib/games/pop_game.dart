import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../models/question.dart';
import '../widgets/visual.dart';

/// Mechanic 1 — Pop / Catch / Feed, built on the Flame 2D engine: soft
/// bubbles float up and the child pops the one Chiku asks for.
/// Host it with `GameWidget(game: BubbleGame(q, onTap))`.
class BubbleGame extends FlameGame {
  final ChoiceQ q;
  final void Function(int index) onTapOption;
  BubbleGame(this.q, this.onTapOption);

  final _r = Random();
  final List<Bubble> bubbles = [];

  @override
  Color backgroundColor() => const Color(0x00000000);

  @override
  Future<void> onLoad() async {
    final n = q.options.length;
    final colW = size.x / n;
    final d = min(colW * .86, size.y * .3).clamp(70.0, 170.0);
    final order = List.generate(n, (i) => i)..shuffle(_r);
    for (var i = 0; i < n; i++) {
      final b = Bubble(
        index: order[i],
        vis: q.options[order[i]],
        diameter: d,
        speed: 28 + _r.nextDouble() * 22,
        phase: _r.nextDouble() * pi * 2,
      )..position = Vector2(colW * (i + .5), size.y * (.45 + _r.nextDouble() * .4));
      bubbles.add(b);
      add(b);
    }
  }

  void tapped(Bubble b) => onTapOption(b.index);

  /// Called by the level when the answer was right: burst the bubble.
  void burst(int index) {
    for (final b in bubbles) {
      if (b.index == index && b.isMounted) {
        b.burst();
        _sparkles(b.position.clone());
      }
    }
  }

  void wobble(int index) {
    for (final b in bubbles) {
      if (b.index == index && b.isMounted) b.wobble();
    }
  }

  void _sparkles(Vector2 at) {
    for (var i = 0; i < 14; i++) {
      final a = i * pi / 7;
      final s = _Spark()..position = at.clone();
      add(s);
      s.add(MoveByEffect(Vector2(cos(a), sin(a)) * (60 + _r.nextDouble() * 50), EffectController(duration: .6, curve: Curves.easeOut)));
      s.add(OpacityEffect.fadeOut(EffectController(duration: .6), onComplete: s.removeFromParent));
    }
  }
}

class _Spark extends CircleComponent {
  _Spark() : super(radius: 6, anchor: Anchor.center, paint: Paint()..color = const Color(0xFFFFEB3B));
}

class Bubble extends PositionComponent with TapCallbacks, HasGameReference<BubbleGame> {
  final int index;
  final Vis vis;
  final double diameter;
  final double speed;
  final double phase;
  double _t = 0;
  bool _popping = false;

  Bubble({required this.index, required this.vis, required this.diameter, required this.speed, required this.phase})
      : super(size: Vector2.all(diameter), anchor: Anchor.center);

  late final TextPaint _tp = TextPaint(
    style: TextStyle(
      fontSize: diameter * (vis.kind == VisKind.emoji ? .5 : .46),
      fontWeight: FontWeight.w900,
      color: const Color(0xFF4A148C),
    ),
  );

  @override
  void update(double dt) {
    super.update(dt);
    if (_popping) return;
    _t += dt;
    position.y -= speed * dt;
    position.x += sin(_t * 1.6 + phase) * 18 * dt;
    if (position.y < diameter * .55) position.y = game.size.y - diameter * .55;
  }

  @override
  void render(Canvas canvas) {
    final c = Offset(diameter / 2, diameter / 2);
    final r = diameter / 2;
    if (vis.kind == VisKind.color) {
      canvas.drawCircle(c, r, Paint()..color = hexColor(vis.value));
    } else {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: const [Color(0xFFFFFFFF), Color(0xFFE1F5FE), Color(0xFFB3E5FC)],
            center: const Alignment(-.3, -.4),
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }
    canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = const Color(0xAAFFFFFF));
    canvas.drawOval(Rect.fromLTWH(r * .45, r * .3, r * .45, r * .25), Paint()..color = const Color(0x99FFFFFF));
    if (vis.kind != VisKind.color) {
      _tp.render(canvas, vis.value, Vector2(r, r * 1.04), anchor: Anchor.center);
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (!_popping) game.tapped(this);
  }

  void wobble() {
    add(SequenceEffect([
      RotateEffect.by(.25, EffectController(duration: .08)),
      RotateEffect.by(-.5, EffectController(duration: .16)),
      RotateEffect.by(.25, EffectController(duration: .08)),
    ]));
  }

  void burst() {
    _popping = true;
    add(ScaleEffect.to(Vector2.all(1.5), EffectController(duration: .18), onComplete: removeFromParent));
  }
}
