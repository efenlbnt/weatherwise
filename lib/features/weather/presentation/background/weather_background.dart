import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/core/theme/weather_palette.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';
import 'package:weatherwise/features/weather/presentation/background/background_loop.dart';
import 'package:weatherwise/features/weather/presentation/background/cloud_painter.dart';
import 'package:weatherwise/features/weather/presentation/background/lightning_painter.dart';
import 'package:weatherwise/features/weather/presentation/background/rain_painter.dart';
import 'package:weatherwise/features/weather/presentation/background/sky_painters.dart';
import 'package:weatherwise/features/weather/presentation/background/snow_painter.dart';

/// A backdrop for [child]: a gradient and moving effects that follow the
/// weather, and fade to the next ones when it changes.
///
/// Without a [condition] (no weather to show yet) it is a plain surface.
/// With "reduce motion" on, nothing moves: the gradient and a still frame of
/// the effects.
class WeatherBackground extends StatefulWidget {
  const new({
    required this.condition,
    required this.isDay,
    required this.themeBrightness,
    required this.child,
    super.key,
  });

  final WeatherCondition? condition;
  final bool isDay;

  /// Brightness of the app theme (not of the one over the backdrop).
  final Brightness themeBrightness;
  final Widget child;

  @override
  State<WeatherBackground> createState() => _WeatherBackgroundState();
}

class _WeatherBackgroundState extends State<WeatherBackground>
    with SingleTickerProviderStateMixin {
  static const _fade = Duration(milliseconds: 600);

  /// One controller drives every painter. It is made by this state's own
  /// ticker, so it stops with the page when the page is offstage.
  late final _controller = AnimationController(
    vsync: this,
    duration: backgroundLoop,
  );

  bool _reduceMotion = false;

  /// The first sky appears at once instead of fading in from the plain
  /// surface: in a background tab animations do not advance, and the page
  /// would stay unreadable (light text on the light surface) until shown.
  bool _skipFade = false;

  bool get _hasEffect => switch (widget.condition) {
    null || WeatherCondition.unknown => false,
    _ => true,
  };

  void _syncTicker() {
    if (_hasEffect && !_reduceMotion) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _syncTicker();
  }

  @override
  void didUpdateWidget(WeatherBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    _skipFade = oldWidget.condition == null && widget.condition != null;
    _syncTicker();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final condition = widget.condition;
    final palette = condition == null
        ? null
        : WeatherPalette.of(
            condition,
            isDay: widget.isDay,
            themeBrightness: widget.themeBrightness,
          );
    final surface = Theme.of(context).colorScheme.surface;
    final duration = _reduceMotion || _skipFade ? Duration.zero : _fade;

    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedContainer(
          duration: duration,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: palette?.gradient ?? [surface, surface, surface],
            ),
          ),
        ),
        // Decoration only: nothing in it takes a touch or is read aloud.
        ExcludeSemantics(
          child: IgnorePointer(
            child: AnimatedSwitcher(
              duration: duration,
              child: palette == null || !_hasEffect
                  ? const SizedBox.shrink(key: ValueKey('none'))
                  : _EffectLayer(
                      key: ValueKey((condition, widget.isDay)),
                      condition: condition!,
                      isDay: widget.isDay,
                      palette: palette,
                      animation: _controller,
                    ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

/// The effects of one condition, painted on a layer of their own so that
/// a new frame of them does not repaint the content.
class _EffectLayer extends StatelessWidget {
  const new({
    required this.condition,
    required this.isDay,
    required this.palette,
    required this.animation,
    super.key,
  });

  final WeatherCondition condition;
  final bool isDay;
  final WeatherPalette palette;
  final Animation<double> animation;

  List<CustomPainter> _painters() {
    CloudPainter clouds(CloudDensity density) => CloudPainter(
      animation: animation,
      color: palette.cloud,
      density: density,
    );
    RainPainter rain(RainIntensity intensity) => RainPainter(
      animation: animation,
      color: palette.particle,
      intensity: intensity,
    );
    SunGlowPainter sun() =>
        SunGlowPainter(animation: animation, color: palette.glow);
    StarPainter stars(StarDensity density) => StarPainter(
      animation: animation,
      color: palette.particle,
      density: density,
    );

    return switch ((condition, isDay)) {
      (WeatherCondition.clear, true) => [sun()],
      (WeatherCondition.clear, false) => [stars(StarDensity.full)],
      (WeatherCondition.partlyCloudy, true) => [
        sun(),
        clouds(CloudDensity.few),
      ],
      (WeatherCondition.partlyCloudy, false) => [
        stars(StarDensity.sparse),
        clouds(CloudDensity.few),
      ],
      (WeatherCondition.cloudy, _) => [clouds(CloudDensity.overcast)],
      (WeatherCondition.fog, _) => [clouds(CloudDensity.fog)],
      (WeatherCondition.drizzle, _) => [rain(RainIntensity.light)],
      (
        WeatherCondition.rain ||
            WeatherCondition.showers ||
            WeatherCondition.freezingRain,
        _,
      ) =>
        [rain(RainIntensity.medium)],
      (WeatherCondition.snow, _) => [
        SnowPainter(animation: animation, color: palette.particle),
      ],
      (WeatherCondition.thunderstorm, _) => [
        rain(RainIntensity.heavy),
        LightningPainter(animation: animation, color: palette.glow),
      ],
      (WeatherCondition.unknown, _) => const [],
    };
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (final painter in _painters())
            CustomPaint(painter: painter, size: Size.infinite),
        ],
      ),
    );
  }
}
