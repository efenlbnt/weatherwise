import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_icon.dart';

Widget _host(Widget child, {bool disableAnimations = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  group('WeatherIcon', () {
    for (final condition in WeatherCondition.values) {
      for (final isDay in [true, false]) {
        testWidgets('${condition.name} (day: $isDay) draws', (tester) async {
          await tester.pumpWidget(
            _host(WeatherIcon(condition: condition, isDay: isDay, size: 48)),
          );
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(
            _host(
              WeatherIcon(
                condition: condition,
                isDay: isDay,
                size: 48,
                animate: true,
              ),
            ),
          );
          for (var i = 0; i < 5; i++) {
            await tester.pump(const Duration(milliseconds: 700));
          }
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('a static icon schedules no frames', (tester) async {
      await tester.pumpWidget(
        _host(const WeatherIcon(condition: WeatherCondition.rain, isDay: true)),
      );
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('only a moving icon gets a layer of its own', (tester) async {
      final layers = find.descendant(
        of: find.byType(WeatherIcon),
        matching: find.byType(RepaintBoundary),
      );
      await tester.pumpWidget(
        _host(const WeatherIcon(condition: WeatherCondition.rain, isDay: true)),
      );
      expect(layers, findsNothing);

      await tester.pumpWidget(
        _host(
          const WeatherIcon(
            condition: WeatherCondition.rain,
            isDay: true,
            animate: true,
          ),
        ),
      );
      expect(layers, findsOneWidget);
    });

    testWidgets('an animated icon keeps ticking', (tester) async {
      await tester.pumpWidget(
        _host(
          const WeatherIcon(
            condition: WeatherCondition.rain,
            isDay: true,
            animate: true,
          ),
        ),
      );
      expect(tester.binding.transientCallbackCount, greaterThan(0));
    });

    testWidgets('reduce motion keeps an animated icon still', (tester) async {
      await tester.pumpWidget(
        _host(
          const WeatherIcon(
            condition: WeatherCondition.rain,
            isDay: true,
            animate: true,
          ),
          disableAnimations: true,
        ),
      );
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('turning animation off stops the ticker', (tester) async {
      Widget icon({required bool animate}) => _host(
        WeatherIcon(
          condition: WeatherCondition.snow,
          isDay: true,
          animate: animate,
        ),
      );
      await tester.pumpWidget(icon(animate: true));
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      await tester.pumpWidget(icon(animate: false));
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('exposes the semantic label, or hides the icon', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const WeatherIcon(
            condition: WeatherCondition.fog,
            isDay: true,
            semanticLabel: 'Foggy',
          ),
        ),
      );
      expect(find.bySemanticsLabel('Foggy'), findsOneWidget);

      await tester.pumpWidget(
        _host(const WeatherIcon(condition: WeatherCondition.fog, isDay: true)),
      );
      expect(find.bySemanticsLabel('Foggy'), findsNothing);
      handle.dispose();
    });
  });

  group('WeatherIconPainter', () {
    const black = Color(0xFF000000);
    WeatherIconPainter painter(WeatherCondition c, {required bool isDay}) =>
        WeatherIconPainter(condition: c, isDay: isDay, color: black);

    test('day and night icons repaint over each other', () {
      for (final c in [WeatherCondition.clear, WeatherCondition.partlyCloudy]) {
        expect(
          painter(c, isDay: true).shouldRepaint(painter(c, isDay: false)),
          isTrue,
        );
      }
    });

    test('different conditions repaint over each other', () {
      expect(
        painter(
          WeatherCondition.rain,
          isDay: true,
        ).shouldRepaint(painter(WeatherCondition.snow, isDay: true)),
        isTrue,
      );
    });

    test('an identical configuration does not repaint', () {
      expect(
        painter(
          WeatherCondition.rain,
          isDay: true,
        ).shouldRepaint(painter(WeatherCondition.rain, isDay: true)),
        isFalse,
      );
    });

    testWidgets('clear day and clear night paint different pixels', (
      tester,
    ) async {
      Future<List<int>> render({required bool isDay}) async {
        final key = GlobalKey();
        await tester.pumpWidget(
          _host(
            RepaintBoundary(
              key: key,
              child: WeatherIcon(
                condition: WeatherCondition.clear,
                isDay: isDay,
                size: 48,
              ),
            ),
          ),
        );
        final bytes = await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage();
          final data = await image.toByteData();
          return data!.buffer.asUint8List().toList();
        });
        return bytes!;
      }

      expect(await render(isDay: true), isNot(await render(isDay: false)));
    });
  });
}
