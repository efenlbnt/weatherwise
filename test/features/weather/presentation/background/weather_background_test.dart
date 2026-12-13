import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/core/theme/weather_palette.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';
import 'package:weatherwise/features/weather/presentation/background/cloud_painter.dart';
import 'package:weatherwise/features/weather/presentation/background/lightning_painter.dart';
import 'package:weatherwise/features/weather/presentation/background/rain_painter.dart';
import 'package:weatherwise/features/weather/presentation/background/sky_painters.dart';
import 'package:weatherwise/features/weather/presentation/background/snow_painter.dart';
import 'package:weatherwise/features/weather/presentation/background/weather_background.dart';

Widget _background(
  WeatherCondition? condition, {
  bool isDay = true,
  bool disableAnimations = false,
  Widget child = const Text('content'),
}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: WeatherBackground(
      condition: condition,
      isDay: isDay,
      themeBrightness: Brightness.light,
      child: child,
    ),
  ),
);

/// The colors of the gradient that is really painted, read from the
/// [DecoratedBox] under the [AnimatedContainer] (not the target it is given).
List<Color> _paintedGradient(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(
      of: find.byType(AnimatedContainer),
      matching: find.byType(DecoratedBox),
    ),
  );
  final decoration = box.decoration as BoxDecoration;
  return (decoration.gradient! as LinearGradient).colors;
}

List<Color> _palette(WeatherCondition condition) => WeatherPalette.of(
  condition,
  isDay: true,
  themeBrightness: Brightness.light,
).gradient;

void main() {
  group('WeatherBackground', () {
    for (final condition in WeatherCondition.values) {
      for (final isDay in [true, false]) {
        testWidgets('paints ${condition.name} day=$isDay over time', (
          tester,
        ) async {
          await tester.pumpWidget(_background(condition, isDay: isDay));
          for (var i = 0; i < 5; i++) {
            await tester.pump(const Duration(seconds: 7));
          }
          expect(tester.takeException(), isNull);
          expect(find.text('content'), findsOneWidget);
        });
      }
    }

    testWidgets('animates a condition with effects', (tester) async {
      await tester.pumpWidget(_background(WeatherCondition.rain));
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      expect(
        find.descendant(
          of: find.byType(WeatherBackground),
          matching: find.byType(RepaintBoundary),
        ),
        findsWidgets,
      );
    });

    testWidgets('does not animate without a condition or an effect', (
      tester,
    ) async {
      await tester.pumpWidget(_background(null));
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pumpWidget(_background(WeatherCondition.unknown));
      // The gradient fades to the new one first.
      await tester.pumpAndSettle();
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('does not animate when animations are disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        _background(WeatherCondition.thunderstorm, disableAnimations: true),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);
      // Still paints: the gradient and a still frame of the effects.
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('stops animating when animations get disabled', (tester) async {
      await tester.pumpWidget(_background(WeatherCondition.snow));
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      await tester.pumpWidget(
        _background(WeatherCondition.snow, disableAnimations: true),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('does not animate offstage', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: TickerMode(
            enabled: false,
            child: WeatherBackground(
              condition: WeatherCondition.rain,
              isDay: true,
              themeBrightness: Brightness.light,
              child: Text('content'),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('keeps its child when the weather arrives', (tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(_background(null, child: Text('a', key: key)));
      final before = tester.element(find.byKey(key));
      await tester.pumpWidget(
        _background(WeatherCondition.rain, child: Text('a', key: key)),
      );
      expect(tester.element(find.byKey(key)), same(before));
    });

    testWidgets('paints the first sky at once, without a fade', (tester) async {
      await tester.pumpWidget(_background(null));
      await tester.pumpWidget(_background(WeatherCondition.clear));
      await tester.pump();
      expect(_paintedGradient(tester), _palette(WeatherCondition.clear));
    });

    testWidgets('fades from one condition to another', (tester) async {
      await tester.pumpWidget(_background(WeatherCondition.clear));
      await tester.pumpWidget(_background(WeatherCondition.rain));
      await tester.pump();
      expect(_paintedGradient(tester), isNot(_palette(WeatherCondition.rain)));
      await tester.pump(const Duration(milliseconds: 600));
      expect(_paintedGradient(tester), _palette(WeatherCondition.rain));
    });
  });

  group('painters', () {
    const color = Color(0xFFFFFFFF);
    const other = Color(0xFF000000);
    const animation = AlwaysStoppedAnimation<double>(0);

    test('rain repaints for another color or intensity only', () {
      final painter = RainPainter(
        animation: animation,
        color: color,
        intensity: RainIntensity.light,
      );
      bool repaints(Color c, RainIntensity i) => painter.shouldRepaint(
        RainPainter(animation: animation, color: c, intensity: i),
      );
      expect(repaints(color, RainIntensity.light), isFalse);
      expect(repaints(other, RainIntensity.light), isTrue);
      expect(repaints(color, RainIntensity.heavy), isTrue);
    });

    test('snow, sun and lightning repaint for another color only', () {
      expect(
        SnowPainter(
          animation: animation,
          color: color,
        ).shouldRepaint(SnowPainter(animation: animation, color: color)),
        isFalse,
      );
      expect(
        SnowPainter(
          animation: animation,
          color: color,
        ).shouldRepaint(SnowPainter(animation: animation, color: other)),
        isTrue,
      );
      expect(
        SunGlowPainter(
          animation: animation,
          color: color,
        ).shouldRepaint(SunGlowPainter(animation: animation, color: other)),
        isTrue,
      );
      expect(
        LightningPainter(
          animation: animation,
          color: color,
        ).shouldRepaint(LightningPainter(animation: animation, color: color)),
        isFalse,
      );
    });

    test('clouds and stars repaint for another color or density', () {
      final clouds = CloudPainter(
        animation: animation,
        color: color,
        density: CloudDensity.few,
      );
      expect(
        clouds.shouldRepaint(
          CloudPainter(
            animation: animation,
            color: color,
            density: CloudDensity.few,
          ),
        ),
        isFalse,
      );
      expect(
        clouds.shouldRepaint(
          CloudPainter(
            animation: animation,
            color: color,
            density: CloudDensity.fog,
          ),
        ),
        isTrue,
      );
      final stars = StarPainter(
        animation: animation,
        color: color,
        density: StarDensity.full,
      );
      expect(
        stars.shouldRepaint(
          StarPainter(
            animation: animation,
            color: other,
            density: StarDensity.full,
          ),
        ),
        isTrue,
      );
    });

    test('every particle count stays moderate', () {
      for (final intensity in RainIntensity.values) {
        expect(intensity.count, lessThanOrEqualTo(120));
      }
      expect(StarDensity.full.count, lessThanOrEqualTo(120));
    });

    test('lightning is a short, seldom flash', () {
      expect(LightningPainter.strengthAt(0), 0);
      expect(
        LightningPainter.strengthAt(
          LightningPainter.flashes.first + LightningPainter.flashLength / 2,
        ),
        closeTo(1, 1e-9),
      );
      expect(LightningPainter.strengthAt(30), 0);
    });

    testWidgets('every painter draws a frame without throwing', (tester) async {
      const ticking = AlwaysStoppedAnimation<double>(0.37);
      final painters = <CustomPainter>[
        for (final i in RainIntensity.values)
          RainPainter(animation: ticking, color: color, intensity: i),
        SnowPainter(animation: ticking, color: color),
        for (final d in CloudDensity.values)
          CloudPainter(animation: ticking, color: color, density: d),
        SunGlowPainter(animation: ticking, color: color),
        for (final d in StarDensity.values)
          StarPainter(animation: ticking, color: color, density: d),
        LightningPainter(
          animation: const AlwaysStoppedAnimation(0.1166),
          color: color,
        ),
      ];
      await tester.pumpWidget(
        Column(
          textDirection: TextDirection.ltr,
          children: [
            for (final painter in painters)
              SizedBox(
                width: 100,
                height: 50,
                child: CustomPaint(painter: painter),
              ),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
