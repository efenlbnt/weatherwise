import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/weather/presentation/background/background_loop.dart';

/// How many slanted streaks fall.
enum RainIntensity {
  light(40),
  medium(80),
  heavy(110);

  new(this.count);

  final int count;
}

class _Drop {
  const new({
    required this.x,
    required this.phase,
    required this.cycles,
    required this.length,
    required this.alpha,
    required this.width,
  });

  final double x;
  final double phase;
  final int cycles;
  final double length;
  final double alpha;
  final double width;
}

/// Generated once: where a streak is at any time is a function of the time.
final Map<RainIntensity, List<_Drop>> _fields = {
  for (final intensity in RainIntensity.values)
    intensity: _generate(intensity.count),
};

List<_Drop> _generate(int count) {
  final random = math.Random(7);
  return List.unmodifiable([
    for (var i = 0; i < count; i++)
      _Drop(
        x: random.nextDouble(),
        phase: random.nextDouble(),
        // 1 to 1.5 falls per second.
        cycles: 120 + random.nextInt(61),
        length: 12 + random.nextDouble() * 16,
        alpha: 0.35 + random.nextDouble() * 0.65,
        width: 1 + random.nextDouble() * 0.6,
      ),
  ]);
}

/// Slanted streaks of rain, over a gradient.
class RainPainter extends CustomPainter {
  new({
    required Animation<double> animation,
    required this.color,
    required this.intensity,
  }) : _animation = animation,
       super(repaint: animation);

  /// How far a streak moves sideways per unit of height.
  static const slant = 0.25;

  final Animation<double> _animation;
  final Color color;
  final RainIntensity intensity;

  final _paint = Paint()..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    final t = _animation.value;
    final reach = size.width + slant * size.height;
    final norm = math.sqrt(1 + slant * slant);
    for (final drop in _fields[intensity]!) {
      final y =
          -drop.length +
          fract(drop.phase + drop.cycles * t) * (size.height + 2 * drop.length);
      final x = drop.x * reach - slant * size.height + slant * y;
      _paint
        ..color = color.withValues(alpha: color.a * drop.alpha)
        ..strokeWidth = drop.width;
      canvas.drawLine(
        Offset(x, y),
        Offset(x + slant * drop.length / norm, y + drop.length / norm),
        _paint,
      );
    }
  }

  @override
  bool shouldRepaint(RainPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.intensity != intensity;
}
