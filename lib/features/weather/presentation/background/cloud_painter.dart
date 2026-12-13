import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/weather/presentation/background/background_loop.dart';

/// How many clouds, how big and where.
enum CloudDensity {
  /// A few clouds in the upper half.
  few(count: 3, top: 0.05, bottom: 0.4, width: 0.55, flatness: 0.6),

  /// Clouds all over.
  overcast(count: 6, top: 0.02, bottom: 0.65, width: 0.8, flatness: 0.55),

  /// Wide, flat banks.
  fog(count: 5, top: 0.2, bottom: 0.9, width: 1.5, flatness: 0.3);

  new({
    required this.count,
    required this.top,
    required this.bottom,
    required this.width,
    required this.flatness,
  });

  final int count;

  /// Band of the height the clouds float in, from top to bottom (0 to 1).
  final double top;
  final double bottom;

  /// Typical width of a cloud, in screens.
  final double width;

  /// Height of a puff in relation to its width.
  final double flatness;
}

/// A puff relative to the width of its cloud.
class _Puff {
  const new(this.dx, this.dy, this.radius);

  final double dx;
  final double dy;
  final double radius;
}

class _Cloud {
  const new({
    required this.y,
    required this.width,
    required this.phase,
    required this.cycles,
    required this.puffs,
  });

  final double y;
  final double width;
  final double phase;
  final int cycles;
  final List<_Puff> puffs;
}

/// Generated once: where a cloud is at any time is a function of the time.
final Map<CloudDensity, List<_Cloud>> _fields = {
  for (final density in CloudDensity.values) density: _generate(density),
};

List<_Cloud> _generate(CloudDensity density) {
  final random = math.Random(3);
  return List.unmodifiable([
    for (var i = 0; i < density.count; i++)
      _Cloud(
        y:
            density.top +
            (density.bottom - density.top) *
                (i + random.nextDouble()) /
                density.count,
        width: density.width * (0.7 + random.nextDouble() * 0.6),
        phase: random.nextDouble(),
        // A crossing of two minutes, or one.
        cycles: 1 + random.nextInt(2),
        puffs: List.unmodifiable([
          for (var p = 0; p < 5; p++)
            _Puff(
              (p - 2) * 0.2 + (random.nextDouble() - 0.5) * 0.1,
              (random.nextDouble() - 0.5) * 0.1,
              0.18 + random.nextDouble() * 0.12,
            ),
        ]),
      ),
  ]);
}

/// Soft clouds drifting by, each a handful of overlapping fading ellipses.
class CloudPainter extends CustomPainter {
  new({
    required Animation<double> animation,
    required this.color,
    required this.density,
  }) : _animation = animation,
       super(repaint: animation);

  final Animation<double> _animation;
  final Color color;
  final CloudDensity density;

  /// A puff of radius 1 around the origin, fading out towards its edge; it
  /// is moved and scaled with the canvas, so nothing is allocated per frame.
  late final _paint = Paint()
    ..shader = ui.Gradient.radial(
      Offset.zero,
      1,
      [
        color,
        color.withValues(alpha: color.a * 0.4),
        color.withValues(alpha: 0),
      ],
      [0, 0.5, 1],
    );

  @override
  void paint(Canvas canvas, Size size) {
    final t = _animation.value;
    for (final cloud in _fields[density]!) {
      final width = cloud.width * size.width;
      final centerX =
          -width +
          fract(cloud.phase + cloud.cycles * t) * (size.width + 2 * width);
      final centerY = cloud.y * size.height;
      for (final puff in cloud.puffs) {
        canvas
          ..save()
          ..translate(centerX + puff.dx * width, centerY + puff.dy * width)
          ..scale(puff.radius * width, puff.radius * width * density.flatness)
          ..drawCircle(Offset.zero, 1, _paint)
          ..restore();
      }
    }
  }

  @override
  bool shouldRepaint(CloudPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.density != density;
}
