import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';
import 'package:weatherwise/features/weather/presentation/widgets/current_conditions.dart';
import 'package:weatherwise/features/weather/presentation/widgets/daily_forecast_list.dart';
import 'package:weatherwise/features/weather/presentation/widgets/hourly_forecast_section.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_details_grid.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_error_view.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_icon.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_skeleton.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/weather.dart';

const _tr = Locale('tr');

/// The content widgets size themselves; the page scrolls them.
Widget _scrollable(Widget child) =>
    SingleChildScrollView(padding: const EdgeInsets.all(16), child: child);

/// A 320 px wide phone with the text 1.5 times larger.
void _useSmallScreenWithLargeText(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(320, 640)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.5;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  final bundle = weatherBundle();

  group('CurrentConditions', () {
    Widget widget() => _scrollable(
      CurrentConditions(bundle: bundle, locationName: 'Istanbul'),
    );

    testWidgets('shows place, temperature, condition, feels-like and the '
        "day's high and low", (tester) async {
      await tester.pumpApp(widget());

      expect(find.text('Istanbul'), findsOneWidget);
      expect(find.text('4°'), findsOneWidget);
      expect(find.text('Clear'), findsOneWidget);
      expect(find.text('Feels like 1°'), findsOneWidget);
      expect(find.text('H: 7°  L: 3°'), findsOneWidget);
      expect(find.bySemanticsLabel('High 7°, low 3°'), findsOneWidget);
      // It is night in the fixture.
      final icon = tester.widget<WeatherIcon>(find.byType(WeatherIcon));
      expect(icon.condition, WeatherCondition.clear);
      expect(icon.isDay, isFalse);
    });

    testWidgets('is localized in Turkish', (tester) async {
      await tester.pumpApp(widget(), locale: _tr);

      expect(find.text('4°'), findsOneWidget);
      expect(find.text('Açık'), findsOneWidget);
      expect(find.text('Hissedilen 1°'), findsOneWidget);
      expect(find.text('Y: 7°  D: 3°'), findsOneWidget);
    });

    testWidgets('leaves out high and low without a daily forecast', (
      tester,
    ) async {
      await tester.pumpApp(
        _scrollable(
          CurrentConditions(
            bundle: bundle.copyWith(daily: const []),
            locationName: 'Istanbul',
          ),
        ),
      );

      expect(find.text('4°'), findsOneWidget);
      expect(find.textContaining('H:'), findsNothing);
    });

    testWidgets('fits a 320 px screen with large text', (tester) async {
      _useSmallScreenWithLargeText(tester);
      await tester.pumpApp(
        _scrollable(
          CurrentConditions(
            bundle: bundle,
            locationName: 'Llanfairpwllgwyngyllgogerychwyrndrobwll',
          ),
        ),
        locale: _tr,
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('WeatherDetailsGrid', () {
    Widget widget() => _scrollable(WeatherDetailsGrid(bundle: bundle));

    testWidgets('shows a card for each detail', (tester) async {
      await tester.pumpApp(widget());

      for (final title in [
        'Wind',
        'Humidity',
        'UV index',
        'Sunrise',
        'Sunset',
        'Precipitation',
      ]) {
        expect(find.text(title), findsOneWidget, reason: title);
      }
      expect(find.text('3 km/h'), findsOneWidget);
      expect(find.text('N'), findsOneWidget);
      expect(find.text('74%'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('Low'), findsOneWidget);
      expect(find.text('08:20'), findsOneWidget);
      expect(find.text('17:36'), findsOneWidget);
      expect(find.text('0 mm'), findsOneWidget);
    });

    testWidgets('is localized in Turkish', (tester) async {
      await tester.pumpApp(widget(), locale: _tr);

      for (final title in [
        'Rüzgar',
        'Nem',
        'UV indeksi',
        'Gün doğumu',
        'Gün batımı',
        'Yağış',
      ]) {
        expect(find.text(title), findsOneWidget, reason: title);
      }
      expect(find.text('3 km/sa'), findsOneWidget);
      expect(find.text('K'), findsOneWidget);
      expect(find.text('%74'), findsOneWidget);
      expect(find.text('Düşük'), findsOneWidget);
    });

    testWidgets('shows a dash and no level when the UV index is unknown', (
      tester,
    ) async {
      await tester.pumpApp(
        _scrollable(
          WeatherDetailsGrid(
            bundle: bundle.copyWith(
              current: bundle.current.copyWith(uvIndex: null),
            ),
          ),
        ),
      );

      expect(find.text('UV index'), findsOneWidget);
      expect(find.text('–'), findsOneWidget);
      expect(find.text('Low'), findsNothing);
    });

    testWidgets('leaves out sunrise and sunset without a daily forecast', (
      tester,
    ) async {
      await tester.pumpApp(
        _scrollable(
          WeatherDetailsGrid(bundle: bundle.copyWith(daily: const [])),
        ),
      );

      expect(find.text('Wind'), findsOneWidget);
      expect(find.text('Precipitation'), findsOneWidget);
      expect(find.text('Sunrise'), findsNothing);
      expect(find.text('Sunset'), findsNothing);
    });

    testWidgets('lays the cards out two per row on a narrow screen', (
      tester,
    ) async {
      _useSmallScreenWithLargeText(tester);
      await tester.pumpApp(widget(), locale: _tr);

      expect(tester.takeException(), isNull);
      final wind = tester.getTopLeft(find.byType(Card).at(0));
      final humidity = tester.getTopLeft(find.byType(Card).at(1));
      final uv = tester.getTopLeft(find.byType(Card).at(2));
      expect(humidity.dy, wind.dy);
      expect(humidity.dx, greaterThan(wind.dx));
      expect(uv.dy, greaterThan(wind.dy));
      expect(uv.dx, wind.dx);
    });

    test('detailsGridColumns grows with the width, from 2 to 4', () {
      expect(detailsGridColumns(0), 2);
      expect(detailsGridColumns(320), 2);
      expect(detailsGridColumns(539), 2);
      expect(detailsGridColumns(540), 3);
      expect(detailsGridColumns(719), 3);
      expect(detailsGridColumns(720), 4);
      expect(detailsGridColumns(2000), 4);
    });
  });

  group('HourlyForecastSection', () {
    Widget widget() =>
        _scrollable(HourlyForecastSection(hourly: bundle.hourly));

    testWidgets('shows the next 24 hours with a temperature chart', (
      tester,
    ) async {
      await tester.pumpApp(widget());

      expect(find.text('Hourly forecast'), findsOneWidget);
      expect(find.byType(LineChart), findsOneWidget);
      // The fixture holds 48 hours from 20:00 on: each time of day appears
      // once only when the list stops after 24.
      for (final hour in ['20:00', '21:00', '00:00', '12:00', '19:00']) {
        expect(find.text(hour), findsOneWidget, reason: hour);
      }
      // 3.7° at 20:00.
      expect(find.text('4°'), findsWidgets);
      expect(find.text('0%'), findsWidgets);
      expect(
        find.bySemanticsLabel(RegExp('^Next 24 hours: between ')),
        findsOneWidget,
      );
    });

    testWidgets('gives the chart one spot per shown hour', (tester) async {
      await tester.pumpApp(widget());

      final chart = tester.widget<LineChart>(find.byType(LineChart));
      final spots = chart.data.lineBarsData.single.spots;
      expect(spots, hasLength(24));
      expect(spots.first, FlSpot(0, bundle.hourly.first.temperature));
      expect(spots.last, FlSpot(23, bundle.hourly[23].temperature));
      for (final spot in spots) {
        expect(spot.y, inExclusiveRange(chart.data.minY, chart.data.maxY));
      }
    });

    testWidgets('is localized in Turkish', (tester) async {
      await tester.pumpApp(widget(), locale: _tr);

      expect(find.text('Saatlik tahmin'), findsOneWidget);
      expect(find.text('20:00'), findsOneWidget);
      expect(find.text('%0'), findsWidgets);
      expect(
        find.bySemanticsLabel(RegExp('^Önümüzdeki 24 saat: ')),
        findsOneWidget,
      );
    });

    testWidgets('shows nothing without hours', (tester) async {
      await tester.pumpApp(
        _scrollable(const HourlyForecastSection(hourly: [])),
      );

      expect(find.text('Hourly forecast'), findsNothing);
      expect(find.byType(LineChart), findsNothing);
    });

    testWidgets('fits a 320 px screen with large text', (tester) async {
      _useSmallScreenWithLargeText(tester);
      await tester.pumpApp(widget(), locale: _tr);

      expect(tester.takeException(), isNull);
      expect(find.byType(LineChart), findsOneWidget);
    });
  });

  group('DailyForecastList', () {
    Widget widget() => _scrollable(DailyForecastList(daily: bundle.daily));

    testWidgets('shows a row for each of the 7 days', (tester) async {
      await tester.pumpApp(widget());

      expect(find.text('Daily forecast'), findsOneWidget);
      // 2026-12-13 is a Sunday; the first row is "Today".
      for (final day in ['Today', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']) {
        expect(find.text(day), findsOneWidget, reason: day);
      }
      expect(find.text('Sun'), findsNothing);
      // Highs: 7.1, 8.3, 9.3, 6.5, 8.3, 11.3, 12.4.
      expect(find.text('7°'), findsNWidgets(2));
      expect(find.text('8°'), findsNWidgets(2));
      expect(find.text('9°'), findsOneWidget);
      expect(find.text('11°'), findsOneWidget);
      expect(find.text('12°'), findsOneWidget);
      // Lows: 2.9, 2.4, 2.1, 1.3, 0.7, 2.1, 3.0.
      expect(find.text('3°'), findsNWidgets(2));
      expect(find.text('2°'), findsNWidgets(3));
      expect(find.text('1°'), findsNWidgets(2));
      // Precipitation chance only where there is one.
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('60%'), findsNWidgets(2));
      expect(find.text('0%'), findsNothing);
      expect(
        find.bySemanticsLabel(
          'Today, Rain, 100% chance of precipitation, High 7°, low 3°',
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Mon, Cloudy, High 8°, low 2°'),
        findsOneWidget,
      );
    });

    testWidgets('is localized in Turkish', (tester) async {
      await tester.pumpApp(widget(), locale: _tr);

      expect(find.text('Günlük tahmin'), findsOneWidget);
      for (final day in ['Bugün', 'Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt']) {
        expect(find.text(day), findsOneWidget, reason: day);
      }
      expect(find.text('%100'), findsOneWidget);
    });

    testWidgets('fits a 320 px screen with large text', (tester) async {
      _useSmallScreenWithLargeText(tester);
      await tester.pumpApp(widget(), locale: _tr);

      expect(tester.takeException(), isNull);
      expect(find.text('Cmt'), findsOneWidget);
    });
  });

  group('WeatherSkeleton', () {
    testWidgets('announces that the weather is loading', (tester) async {
      await tester.pumpApp(_scrollable(const WeatherSkeleton()));

      expect(find.bySemanticsLabel('Loading weather…'), findsOneWidget);

      await tester.pumpApp(_scrollable(const WeatherSkeleton()), locale: _tr);
      await tester.pump();

      expect(find.bySemanticsLabel('Hava durumu yükleniyor…'), findsOneWidget);
    });

    testWidgets('fits a 320 px screen with large text', (tester) async {
      _useSmallScreenWithLargeText(tester);
      await tester.pumpApp(_scrollable(const WeatherSkeleton()));
      await tester.pump(const Duration(milliseconds: 500));

      expect(tester.takeException(), isNull);
    });
  });

  group('WeatherErrorView', () {
    testWidgets('explains the failure and retries on demand', (tester) async {
      var retries = 0;
      await tester.pumpApp(
        WeatherErrorView(
          failure: const NetworkFailure(),
          onRetry: () => retries++,
        ),
      );

      expect(find.text("Couldn't load the weather"), findsOneWidget);
      expect(
        find.text('Check your internet connection and try again.'),
        findsOneWidget,
      );
      expect(retries, 0);

      await tester.tap(find.text('Try again'));

      expect(retries, 1);
    });

    const bodies = <AppFailure, String>{
      NetworkFailure(): 'Check your internet connection and try again.',
      ServerFailure():
          "The weather service isn't responding. Please try again later.",
      ParsingFailure(): 'Something went wrong. Please try again.',
      UnknownFailure(): 'Something went wrong. Please try again.',
    };

    for (final MapEntry(key: failure, value: body) in bodies.entries) {
      testWidgets('${failure.runtimeType} has its own message', (tester) async {
        await tester.pumpApp(
          WeatherErrorView(failure: failure, onRetry: () {}),
        );

        expect(find.text(body), findsOneWidget);
      });
    }

    testWidgets('is localized in Turkish', (tester) async {
      var retries = 0;
      await tester.pumpApp(
        WeatherErrorView(
          failure: const ServerFailure(),
          onRetry: () => retries++,
        ),
        locale: _tr,
      );

      expect(find.text('Hava durumu yüklenemedi'), findsOneWidget);
      expect(
        find.text(
          'Hava durumu servisi yanıt vermiyor. '
          'Lütfen daha sonra tekrar dene.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Tekrar dene'));

      expect(retries, 1);
    });

    testWidgets('fits a 320 px screen with large text', (tester) async {
      _useSmallScreenWithLargeText(tester);
      await tester.pumpApp(
        WeatherErrorView(failure: const ServerFailure(), onRetry: () {}),
        locale: _tr,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Tekrar dene'), findsOneWidget);
    });
  });
}
