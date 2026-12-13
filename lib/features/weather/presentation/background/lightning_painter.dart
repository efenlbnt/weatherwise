import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/weather/presentation/background/background_loop.dart';

/// Now and then a short flash over the whole backdrop.
class LightningPainter extends CustomPainter {
  new({required Animation<double> animation, required this.color})
    : _animation = animation,
      super(repaint: animation);

  /// When flashes start, in seconds into the loop; the close pairs are the
  /// double flash of one bolt.
  static const flashes = [14.0, 41.0, 41.4, 83.0, 109.0, 109.35];

  /// How long a flash lasts, in seconds.
  static const flashLength = 0.25;

  static const _peak = 0.4;

  final Animation<double> _animation;
  final Color color;

  final _paint = Paint();

  /// The strength of the flash at [seconds] into the loop, 0 to 1.
  static double strengthAt(double seconds) {
    var strength = 0.0;
    for (final start in flashes) {
      final into = (seconds - start) / flashLength;
      if (into < 0 || into >= 1) continue;
      // Up and down again: a triangle.
      final shape = 1 - (2 * into - 1).abs();
      if (shape > strength) strength = shape;
    }
    return strength;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final strength = strengthAt(_animation.value * backgroundLoopSeconds);
    if (strength == 0) return;
    _paint.color = color.withValues(alpha: color.a * _peak * strength);
    canvas.drawRect(Offset.zero & size, _paint);
  }

  @override
  bool shouldRepaint(LightningPainter oldDelegate) =>
      oldDelegate.color != color;
}
