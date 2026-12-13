import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// A faint glow of the sun in the upper right corner, breathing slowly.
class SunGlowPainter extends CustomPainter {
  new({required Animation<double> animation, required this.color})
    : _animation = animation,
      super(repaint: animation);

  /// Breaths per loop.
  static const _breaths = 8;

  final Animation<double> _animation;
  final Color color;

  /// A glow of radius 1 around the origin; moved and scaled with the canvas.
  late final _paint = Paint()
    ..shader = ui.Gradient.radial(
      Offset.zero,
      1,
      [
        color,
        color.withValues(alpha: color.a * 0.35),
        color.withValues(alpha: 0),
      ],
      [0, 0.35, 1],
    );

  @override
  void paint(Canvas canvas, Size size) {
    final breath = math.sin(2 * math.pi * _breaths * _animation.value);
    final radius = size.shortestSide * 0.85 * (1 + 0.04 * breath);
    canvas
      ..save()
      ..translate(size.width * 0.85, size.height * 0.08)
      ..scale(radius)
      ..drawCircle(Offset.zero, 1, _paint)
      ..restore();
  }

  @override
  bool shouldRepaint(SunGlowPainter oldDelegate) => oldDelegate.color != color;
}

/// How many stars.
enum StarDensity {
  sparse(25),
  full(70);

  new(this.count);

  final int count;
}

class _Star {
  const new({
    required this.x,
    required this.y,
    required this.radius,
    required this.phase,
    required this.cycles,
  });

  final double x;
  final double y;
  final double radius;
  final double phase;

  /// Twinkles per loop; 0 for a star that does not.
  final int cycles;
}

/// Generated once; the position never changes, only the brightness.
final _stars = List<_Star>.unmodifiable(() {
  final random = math.Random(5);
  return [
    for (var i = 0; i < StarDensity.full.count; i++)
      _Star(
        x: random.nextDouble(),
        y: random.nextDouble() * 0.7,
        radius: 0.6 + random.nextDouble() * 1.1,
        phase: random.nextDouble(),
        // Every third one is steady; the rest twinkle every 5 to 20 seconds.
        cycles: i % 3 == 0 ? 0 : 6 + random.nextInt(19),
      ),
  ];
}());

/// Stars in the upper part of the sky, a few of them twinkling.
class StarPainter extends CustomPainter {
  new({
    required Animation<double> animation,
    required this.color,
    required this.density,
  }) : _animation = animation,
       super(repaint: animation);

  final Animation<double> _animation;
  final Color color;
  final StarDensity density;

  final _paint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    final t = _animation.value;
    for (var i = 0; i < density.count; i++) {
      final star = _stars[i];
      final twinkle = star.cycles == 0
          ? 1.0
          : 0.65 +
                0.35 * math.sin(2 * math.pi * (star.phase + star.cycles * t));
      _paint.color = color.withValues(alpha: color.a * twinkle);
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.radius,
        _paint,
      );
    }
  }

  @override
  bool shouldRepaint(StarPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.density != density;
}
