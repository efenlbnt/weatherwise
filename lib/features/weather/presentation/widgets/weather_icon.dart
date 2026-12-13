import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';

/// Line icon of a [WeatherCondition], drawn with a [CustomPainter] on a
/// 24x24 canvas scaled to [size]. It takes its color from the ambient
/// [IconTheme].
///
/// With [animate] the icon loops gently (sun rays turn, drops fall, the
/// cloud sways, lightning flashes). It stays still when the platform asks to
/// reduce motion, and a static icon creates no ticker at all, so long lists
/// of them are cheap.
class WeatherIcon extends StatefulWidget {
  const new({
    required this.condition,
    required this.isDay,
    this.size = 24,
    this.animate = false,
    this.semanticLabel,
    super.key,
  });

  final WeatherCondition condition;
  final bool isDay;
  final double size;
  final bool animate;

  /// Announced by screen readers; the icon is hidden from them when null.
  final String? semanticLabel;

  @override
  State<WeatherIcon> createState() => _WeatherIconState();
}

class _WeatherIconState extends State<WeatherIcon>
    with TickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncController();
  }

  @override
  void didUpdateWidget(WeatherIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncController();
  }

  void _syncController() {
    final shouldAnimate =
        widget.animate && !MediaQuery.disableAnimationsOf(context);
    if (shouldAnimate && _controller == null) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 6),
      )..repeat();
    } else if (!shouldAnimate && _controller != null) {
      _controller!.dispose();
      _controller = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The ambient icon theme always has a color (it falls back to black).
    final paint = CustomPaint(
      size: Size.square(widget.size),
      painter: WeatherIconPainter(
        condition: widget.condition,
        isDay: widget.isDay,
        color: IconTheme.of(context).color!,
        progress: _controller,
      ),
    );
    // Only a moving icon needs a layer of its own.
    final icon = _controller == null ? paint : RepaintBoundary(child: paint);
    final label = widget.semanticLabel;
    return label == null
        ? ExcludeSemantics(child: icon)
        : Semantics(
            label: label,
            image: true,
            child: ExcludeSemantics(child: icon),
          );
  }
}

/// Paints one weather icon; [progress] (0..1, looping) animates it, null
/// gives the static frame.
class WeatherIconPainter extends CustomPainter {
  new({
    required this.condition,
    required this.isDay,
    required this.color,
    this.progress,
  }) : super(repaint: progress);

  final WeatherCondition condition;
  final bool isDay;
  final Color color;
  final Animation<double>? progress;

  static const _canvas = 24.0;
  static const _stroke = 1.8;

  /// The one pen of every stroke; set again before each use.
  final Paint _pen = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / _canvas, size.height / _canvas);
    final t = progress?.value;
    final animated = t != null;
    final phase = t ?? 0;
    final sway = animated ? math.sin(phase * 2 * math.pi) * 0.6 : 0.0;

    Paint line([double width = _stroke, double opacity = 1]) => _pen
      ..color = color.withValues(alpha: opacity)
      ..strokeWidth = width;

    // Cloud outline moved by [dx]/[dy] and scaled around the origin.
    Path cloud({double dx = 0, double dy = 0, double scale = 1}) =>
        _cloudPath().transform(
          (Matrix4.identity()
                ..translateByDouble(dx, dy, 0, 1)
                ..scaleByDouble(scale, scale, 1, 1))
              .storage,
        );

    // A falling element: drifts down and fades in and out while animated.
    void falling(int index, int count, void Function(Offset, double) draw) {
      final frac = animated ? (phase * 2 + index / count) % 1 : 0.5;
      final opacity = animated ? math.sin(frac * math.pi) : 1.0;
      draw(Offset(0, (frac - 0.5) * 3), opacity);
    }

    void drop(double x, double y, double length, double width, int i, int n) =>
        falling(i, n, (shift, opacity) {
          canvas.drawLine(
            Offset(x + shift.dx, y + shift.dy),
            Offset(x - 0.8 + shift.dx, y + length + shift.dy),
            line(width, opacity),
          );
        });

    void flake(double x, double y, int i, int n) =>
        falling(i, n, (shift, opacity) {
          final c = Offset(x, y) + shift;
          for (var k = 0; k < 3; k++) {
            final a = k * math.pi / 3;
            final d = Offset(math.cos(a), math.sin(a)) * 1.5;
            canvas.drawLine(c - d, c + d, line(1.3, opacity));
          }
        });

    void drawCloudWithPrecip() {
      canvas.drawPath(cloud(dx: sway, dy: -3), line());
    }

    switch (condition) {
      case WeatherCondition.clear:
        if (isDay) {
          _sun(canvas, const Offset(12, 12), 4.2, phase * math.pi / 2, line);
        } else {
          _moon(canvas, const Offset(12, 12), 7.5, line());
        }
      case WeatherCondition.partlyCloudy:
        final front = cloud(dx: 3 + sway, dy: 4, scale: 0.78);
        canvas
          ..save()
          ..clipPath(
            Path.combine(
              PathOperation.difference,
              Path()..addRect(const Rect.fromLTWH(0, 0, _canvas, _canvas)),
              front,
            ),
          );
        if (isDay) {
          _sun(canvas, const Offset(9, 9), 3.4, phase * math.pi / 2, line);
        } else {
          _moon(canvas, const Offset(9, 9), 6, line());
        }
        canvas
          ..restore()
          ..drawPath(front, line());
      case WeatherCondition.cloudy:
        canvas.drawPath(cloud(dx: sway, dy: 0.5), line());
      case WeatherCondition.fog:
        drawCloudWithPrecip();
        for (var i = 0; i < 2; i++) {
          final shift = animated
              ? math.sin((phase + i / 2) * 2 * math.pi)
              : 0.0;
          final y = 18.5 + i * 3;
          canvas.drawLine(Offset(6 + shift, y), Offset(18 + shift, y), line());
        }
      case WeatherCondition.drizzle:
        drawCloudWithPrecip();
        for (var i = 0; i < 4; i++) {
          drop(7.5 + i * 3, i.isEven ? 18 : 20.5, 0.8, _stroke, i, 4);
        }
      case WeatherCondition.rain:
        drawCloudWithPrecip();
        for (var i = 0; i < 3; i++) {
          drop(8.5 + i * 3.5, 18, 3.2, _stroke, i, 3);
        }
      case WeatherCondition.freezingRain:
        drawCloudWithPrecip();
        drop(8.5, 18, 3.2, _stroke, 0, 3);
        drop(12, 18, 3.2, _stroke, 1, 3);
        flake(16.5, 19.5, 2, 3);
      case WeatherCondition.showers:
        drawCloudWithPrecip();
        for (var i = 0; i < 3; i++) {
          drop(8.5 + i * 3.5, 18, 3.2, 2.8, i, 3);
        }
      case WeatherCondition.snow:
        drawCloudWithPrecip();
        flake(8, 19, 0, 3);
        flake(12.5, 21, 1, 3);
        flake(17, 19, 2, 3);
      case WeatherCondition.thunderstorm:
        drawCloudWithPrecip();
        final flash = animated && phase > 0.2 && phase < 0.85 ? 0.35 : 1.0;
        canvas.drawPath(
          Path()
            ..moveTo(13, 15)
            ..lineTo(10, 19)
            ..lineTo(13.5, 19)
            ..lineTo(11, 23),
          line(_stroke, flash),
        );
      case WeatherCondition.unknown:
        canvas
          ..drawPath(
            Path()
              ..moveTo(9, 8.5)
              ..cubicTo(9, 3.5, 15, 3.5, 15, 8.5)
              ..cubicTo(15, 12, 12, 12, 12, 15),
            line(),
          )
          ..drawCircle(const Offset(12, 20), 0.4, line());
    }
    canvas.restore();
  }

  void _sun(
    Canvas canvas,
    Offset center,
    double radius,
    double rotation,
    Paint Function([double, double]) line,
  ) {
    canvas.drawCircle(center, radius, line());
    for (var i = 0; i < 8; i++) {
      final a = rotation + i * math.pi / 4;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        center + dir * (radius + 2),
        center + dir * (radius + 4),
        line(),
      );
    }
  }

  void _moon(Canvas canvas, Offset center, double radius, Paint paint) {
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
      Path()..addOval(
        Rect.fromCircle(
          center: center + Offset(radius * 0.55, -radius * 0.45),
          radius: radius * 0.85,
        ),
      ),
    );
    canvas.drawPath(crescent, paint);
  }

  /// Union of three circles and a base, spanning roughly x 5..20, y 8..18.
  static Path _cloudPath() {
    Path circle(double x, double y, double r) =>
        Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r));
    return Path.combine(
      PathOperation.union,
      Path.combine(PathOperation.union, circle(8, 15, 3), circle(12, 12, 4)),
      Path.combine(
        PathOperation.union,
        circle(16.5, 14.5, 3.5),
        Path()..addRect(const Rect.fromLTRB(8, 14, 16.5, 18)),
      ),
    );
  }

  @override
  bool shouldRepaint(WeatherIconPainter oldDelegate) =>
      oldDelegate.condition != condition ||
      oldDelegate.isDay != isDay ||
      oldDelegate.color != color ||
      oldDelegate.progress != progress;
}
