import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/weather/presentation/background/background_loop.dart';

class _Flake {
  const new({
    required this.x,
    required this.phase,
    required this.cycles,
    required this.sway,
    required this.swayPhase,
    required this.swayCycles,
    required this.radius,
    required this.alpha,
  });

  final double x;
  final double phase;
  final int cycles;
  final double sway;
  final double swayPhase;
  final int swayCycles;
  final double radius;
  final double alpha;
}

/// Generated once: where a flake is at any time is a function of the time.
final List<_Flake> _flakes = _generate(90);

List<_Flake> _generate(int count) {
  final random = math.Random(11);
  return List.unmodifiable([
    for (var i = 0; i < count; i++)
      _Flake(
        x: random.nextDouble(),
        phase: random.nextDouble(),
        // A fall of 7 to 12 seconds.
        cycles: 10 + random.nextInt(9),
        sway: 6 + random.nextDouble() * 14,
        swayPhase: random.nextDouble(),
        swayCycles: 8 + random.nextInt(9),
        radius: 1.5 + random.nextDouble() * 2.5,
        alpha: 0.45 + random.nextDouble() * 0.45,
      ),
  ]);
}

/// Snowflakes drifting down slowly, swaying a little.
class SnowPainter extends CustomPainter {
  new({required Animation<double> animation, required this.color})
    : _animation = animation,
      super(repaint: animation);

  final Animation<double> _animation;
  final Color color;

  final _paint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    final t = _animation.value;
    for (final flake in _flakes) {
      final y =
          -flake.radius +
          fract(flake.phase + flake.cycles * t) *
              (size.height + 2 * flake.radius);
      final x =
          flake.x * size.width +
          flake.sway *
              math.sin(2 * math.pi * (flake.swayPhase + flake.swayCycles * t));
      _paint.color = color.withValues(alpha: color.a * flake.alpha);
      canvas.drawCircle(Offset(x, y), flake.radius, _paint);
    }
  }

  @override
  bool shouldRepaint(SnowPainter oldDelegate) => oldDelegate.color != color;
}
