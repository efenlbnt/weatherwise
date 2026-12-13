import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/outfit/domain/outfit_engine.dart';
import 'package:weatherwise/features/outfit/domain/outfit_input.dart';
import 'package:weatherwise/features/outfit/domain/outfit_item.dart';
import 'package:weatherwise/features/outfit/domain/outfit_reason.dart';
import 'package:weatherwise/features/outfit/domain/thermal_sensitivity.dart';
import 'package:weatherwise/features/outfit/presentation/outfit_card.dart';
import 'package:weatherwise/features/outfit/presentation/outfit_details_sheet.dart';
import 'package:weatherwise/features/outfit/presentation/outfit_item_badge.dart';
import 'package:weatherwise/features/outfit/presentation/outfit_labels.dart';
import 'package:weatherwise/features/weather/domain/weather_bundle.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/weather.dart';

const _tr = Locale('tr');

/// The card sizes itself; the page scrolls it.
Widget _card(WeatherBundle bundle) => SingleChildScrollView(
  padding: const EdgeInsets.all(16),
  child: OutfitCard(bundle: bundle),
);

/// The fixture feeling like [apparentTemperature]°.
WeatherBundle _feelingLike(double apparentTemperature) {
  final bundle = weatherBundle();
  return bundle.copyWith(
    current: bundle.current.copyWith(apparentTemperature: apparentTemperature),
  );
}

/// The fixture (20:30) with a 70% chance of rain at 22:00.
WeatherBundle _rainAtTen() {
  final bundle = weatherBundle();
  return bundle.copyWith(
    hourly: [
      for (final hour in bundle.hourly)
        if (hour.time == DateTime.utc(2026, 12, 13, 22))
          hour.copyWith(
            precipitationProbability: 70,
            condition: WeatherCondition.rain,
          )
        else
          hour,
    ],
  );
}

/// As many pieces and reasons as the engine gives at once: freezing, rain,
/// wind, strong sun and a big temperature swing.
WeatherBundle _everythingAtOnce() {
  final bundle = _rainAtTen();
  return bundle.copyWith(
    current: bundle.current.copyWith(apparentTemperature: -12, windSpeed: 45),
    hourly: [
      for (final hour in bundle.hourly)
        if (hour.time == DateTime.utc(2026, 12, 13, 22))
          hour.copyWith(uvIndex: 8)
        else
          hour,
    ],
    daily: [
      bundle.daily.first.copyWith(
        temperatureMin: -14,
        temperatureMax: 2,
        uvIndexMax: 8,
      ),
      ...bundle.daily.skip(1),
    ],
  );
}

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
  // Feels like 0.9°, no rain left today: sweater, trousers, coat, boots and
  // a scarf, because it is cold.
  final bundle = weatherBundle();

  /// The pieces pictured inside [of], in order.
  List<OutfitItem> pictured(WidgetTester tester, Finder of) => [
    for (final badge in tester.widgetList<OutfitItemBadge>(
      find.descendant(of: of, matching: find.byType(OutfitItemBadge)),
    ))
      badge.item,
  ];

  Finder inSheet(Finder finder) =>
      find.descendant(of: find.byType(OutfitDetailsSheet), matching: finder);

  group('OutfitCard', () {
    testWidgets('pictures the pieces in wearing order and gives the first '
        'reason', (tester) async {
      await tester.pumpApp(_card(bundle));
      await tester.pump();

      expect(find.text('What to wear today?'), findsOneWidget);
      expect(pictured(tester, find.byType(OutfitCard)), [
        OutfitItem.sweater,
        OutfitItem.trousers,
        OutfitItem.coat,
        OutfitItem.boots,
        OutfitItem.scarf,
      ]);
      expect(find.text('Feels like 1° — dress warmly'), findsOneWidget);
    });

    testWidgets('is localized in Turkish', (tester) async {
      await tester.pumpApp(_card(bundle), locale: _tr);
      await tester.pump();

      expect(find.text('Bugün ne giymeli?'), findsOneWidget);
      expect(find.text('Hissedilen 1° — kalın giyin'), findsOneWidget);
    });

    testWidgets('reads the whole outfit as one button', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpApp(_card(bundle));
      await tester.pump();

      expect(
        tester.getSemantics(find.byType(InkWell)),
        isSemantics(
          label:
              'What to wear today? Sweater, Trousers, Coat, Boots, Scarf. '
              'Feels like 1° — dress warmly',
          isButton: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('says when rain is most likely', (tester) async {
      await tester.pumpApp(_card(_rainAtTen()));
      await tester.pump();

      expect(
        find.text('70% chance of rain around 22:00 — take an umbrella'),
        findsOneWidget,
      );
      expect(
        pictured(tester, find.byType(OutfitCard)),
        contains(OutfitItem.umbrella),
      );
    });

    testWidgets('says when rain is most likely, in Turkish', (tester) async {
      await tester.pumpApp(_card(_rainAtTen()), locale: _tr);
      await tester.pump();

      expect(
        find.text('Saat 22:00 civarında %70 yağmur ihtimali — şemsiye al'),
        findsOneWidget,
      );
    });

    testWidgets('speaks of the whole day without hourly data', (tester) async {
      // The day itself is rainy in the fixture: 100%.
      await tester.pumpApp(_card(bundle.copyWith(hourly: const [])));
      await tester.pump();

      expect(
        find.text('100% chance of rain today — take an umbrella'),
        findsOneWidget,
      );
    });

    testWidgets('speaks of the whole day without hourly data, in Turkish', (
      tester,
    ) async {
      await tester.pumpApp(
        _card(bundle.copyWith(hourly: const [])),
        locale: _tr,
      );
      await tester.pump();

      expect(
        find.text('Bugün %100 yağmur ihtimali — şemsiye al'),
        findsOneWidget,
      );
    });

    testWidgets('follows the stored sensitivity', (tester) async {
      // 11° is cool; three degrees colder it is cold.
      await tester.pumpApp(
        _card(_feelingLike(11)),
        sensitivityRepository: FakeSensitivityRepository(
          ThermalSensitivity.feelsCold,
        ),
      );
      await tester.pump();

      expect(pictured(tester, find.byType(OutfitCard)), [
        OutfitItem.sweater,
        OutfitItem.trousers,
        OutfitItem.coat,
        OutfitItem.boots,
        OutfitItem.scarf,
      ]);
    });

    testWidgets('fits a 320 px screen with large text', (tester) async {
      _useSmallScreenWithLargeText(tester);
      await tester.pumpApp(_card(_everythingAtOnce()), locale: _tr);
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(pictured(tester, find.byType(OutfitCard)), hasLength(10));
    });
  });

  group('OutfitDetailsSheet', () {
    Future<void> openSheet(WidgetTester tester) async {
      await tester.tap(find.byType(OutfitCard));
      await tester.pumpAndSettle();
    }

    /// Picks the sensitivity called [label], at the end of the sheet.
    Future<void> choose(WidgetTester tester, String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pump();
    }

    testWidgets('opens on a tap on the card and names every piece under its '
        'category', (tester) async {
      await tester.pumpApp(_card(bundle));
      await tester.pump();
      expect(find.byType(OutfitDetailsSheet), findsNothing);

      await openSheet(tester);

      expect(find.byType(OutfitDetailsSheet), findsOneWidget);
      for (final text in [
        'What to wear today?',
        'Top',
        'Sweater',
        'Bottom',
        'Trousers',
        'Outerwear',
        'Coat',
        'Footwear',
        'Boots',
        'Accessories',
        'Scarf',
        'Why?',
        'Feels like 1° — dress warmly',
        'How do you feel the temperature?',
        'I get cold',
        'Normal',
        'I run warm',
      ]) {
        expect(inSheet(find.text(text)), findsOneWidget, reason: text);
      }
      expect(
        tester
            .widget<SegmentedButton<ThermalSensitivity>>(
              find.byType(SegmentedButton<ThermalSensitivity>),
            )
            .selected,
        {ThermalSensitivity.neutral},
      );
    });

    testWidgets('is localized in Turkish', (tester) async {
      await tester.pumpApp(_card(bundle), locale: _tr);
      await tester.pump();
      await openSheet(tester);

      for (final text in [
        'Bugün ne giymeli?',
        'Üst',
        'Kazak',
        'Alt',
        'Pantolon',
        'Dış giyim',
        'Mont',
        'Ayakkabı',
        'Bot',
        'Aksesuarlar',
        'Atkı',
        'Neden?',
        'Hissedilen 1° — kalın giyin',
        'Sıcaklık hassasiyetin',
        'Çabuk üşürüm',
        'Normal',
        'Çabuk ısınırım',
      ]) {
        expect(inSheet(find.text(text)), findsOneWidget, reason: text);
      }
    });

    testWidgets('leaves out the categories without a piece', (tester) async {
      // Mild and dry: T-shirt, trousers and sneakers.
      final mild = _feelingLike(20);
      await tester.pumpApp(_card(mild));
      await tester.pump();
      await openSheet(tester);

      expect(pictured(tester, find.byType(OutfitDetailsSheet)), [
        OutfitItem.tShirt,
        OutfitItem.trousers,
        OutfitItem.sneakers,
      ]);
      expect(find.text('Outerwear'), findsNothing);
      expect(find.text('Accessories'), findsNothing);
    });

    testWidgets('lists every reason, most important first', (tester) async {
      await tester.pumpApp(_card(_everythingAtOnce()));
      await tester.pump();
      await openSheet(tester);

      final reasons = [
        '70% chance of rain around 22:00 — take an umbrella',
        'Feels like -12° — bundle up',
        'Wind 45 km/h — it will feel cooler',
        'UV 8 — put on sunscreen',
        '-14° to 2° today — dress in layers',
      ];
      for (final reason in reasons) {
        await tester.scrollUntilVisible(
          inSheet(find.text(reason)),
          100,
          scrollable: inSheet(find.byType(Scrollable)),
        );
      }
      final tops = [
        for (final reason in reasons)
          tester.getTopLeft(inSheet(find.text(reason))).dy,
      ];
      expect(tops, orderedEquals([...tops]..sort()));
    });

    testWidgets('a new sensitivity changes the outfit at once and is '
        'stored', (tester) async {
      final repository = FakeSensitivityRepository();
      // 11° is cool; three degrees colder it is cold.
      await tester.pumpApp(
        _card(_feelingLike(11)),
        sensitivityRepository: repository,
      );
      await tester.pump();
      const cool = [
        OutfitItem.longSleeve,
        OutfitItem.trousers,
        OutfitItem.lightJacket,
        OutfitItem.sneakers,
      ];
      const cold = [
        OutfitItem.sweater,
        OutfitItem.trousers,
        OutfitItem.coat,
        OutfitItem.boots,
        OutfitItem.scarf,
      ];
      expect(pictured(tester, find.byType(OutfitCard)), cool);

      await openSheet(tester);
      expect(pictured(tester, find.byType(OutfitDetailsSheet)), cool);
      expect(find.text('A bit warmer than usual, as you prefer'), findsNothing);

      await choose(tester, 'I get cold');

      expect(pictured(tester, find.byType(OutfitDetailsSheet)), cold);
      expect(pictured(tester, find.byType(OutfitCard)), cold);
      expect(
        inSheet(find.text('Feels like 11° — dress warmly')),
        findsOneWidget,
      );
      expect(
        find.text('A bit warmer than usual, as you prefer'),
        findsOneWidget,
      );
      expect(repository.saves, [ThermalSensitivity.feelsCold]);
      expect(repository.stored, ThermalSensitivity.feelsCold);

      await choose(tester, 'I run warm');

      // Three degrees warmer than 11° is still cool.
      expect(pictured(tester, find.byType(OutfitDetailsSheet)), cool);
      expect(repository.saves, [
        ThermalSensitivity.feelsCold,
        ThermalSensitivity.feelsWarm,
      ]);
    });

    testWidgets('keeps the new sensitivity when it cannot be stored', (
      tester,
    ) async {
      final repository = FakeSensitivityRepository()
        ..saveError = Exception('disk full');
      await tester.pumpApp(
        _card(_feelingLike(11)),
        sensitivityRepository: repository,
      );
      await tester.pump();
      await openSheet(tester);

      await choose(tester, 'I get cold');

      expect(tester.takeException(), isNull);
      expect(
        pictured(tester, find.byType(OutfitCard)),
        contains(OutfitItem.coat),
      );
    });

    for (final size in const [Size(390, 844), Size(1280, 800)]) {
      testWidgets('is at most 560 wide on ${size.width.round()}×'
          '${size.height.round()}', (tester) async {
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpApp(_card(_everythingAtOnce()));
        await tester.pump();
        await openSheet(tester);

        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(OutfitDetailsSheet)).width,
          size.width < 560 ? size.width : 560,
        );
      });
    }

    testWidgets('fits a 320 px screen with large text', (tester) async {
      _useSmallScreenWithLargeText(tester);
      await tester.pumpApp(_card(_everythingAtOnce()), locale: _tr);
      await tester.pump();
      await openSheet(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(OutfitDetailsSheet), findsOneWidget);
    });
  });

  group('labels', () {
    /// Values no real day combines, so that every sentence has its numbers.
    const input = OutfitInput(
      apparentTemperature: 12,
      temperatureMin: 9,
      temperatureMax: 21,
      precipitationProbability: 70,
      isSnow: false,
      windSpeed: 35,
      uvIndex: 8,
      sensitivity: ThermalSensitivity.neutral,
    );

    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);

      test('every item has a name and a picture ($locale)', () {
        for (final item in OutfitItem.values) {
          expect(
            outfitItemLabel(l10n, item).trim(),
            isNotEmpty,
            reason: '$item',
          );
          expect(outfitItemEmoji(item), isNotEmpty, reason: '$item');
        }
        expect({
          for (final item in OutfitItem.values) outfitItemLabel(l10n, item),
        }, hasLength(OutfitItem.values.length));
      });

      test('every reason has a sentence, with and without a time '
          '($locale)', () {
        for (final reason in OutfitReason.values) {
          for (final time in [null, DateTime.utc(2026, 12, 13, 15)]) {
            expect(
              outfitReasonLabel(
                l10n,
                reason,
                input: input,
                precipitationTime: time,
              ).trim(),
              isNotEmpty,
              reason: '$reason',
            );
          }
        }
        expect({
          for (final reason in OutfitReason.values)
            outfitReasonLabel(l10n, reason, input: input),
        }, hasLength(OutfitReason.values.length));
      });

      test('every sensitivity has a name ($locale)', () {
        for (final sensitivity in ThermalSensitivity.values) {
          expect(thermalSensitivityLabel(l10n, sensitivity).trim(), isNotEmpty);
        }
      });
    }

    test('the sentences carry the values they are based on, in Turkish', () {
      final l10n = lookupAppLocalizations(_tr);
      String label(OutfitReason reason, {DateTime? time}) => outfitReasonLabel(
        l10n,
        reason,
        input: input,
        precipitationTime: time,
      );

      expect(
        label(OutfitReason.rainLikely, time: DateTime.utc(2026, 12, 13, 15)),
        'Saat 15:00 civarında %70 yağmur ihtimali — şemsiye al',
      );
      expect(
        label(OutfitReason.rainLikely),
        'Bugün %70 yağmur ihtimali — şemsiye al',
      );
      expect(
        label(OutfitReason.snow, time: DateTime.utc(2026, 12, 13, 15)),
        'Saat 15:00 civarında %70 kar ihtimali — bot giy',
      );
      expect(label(OutfitReason.snow), 'Bugün %70 kar ihtimali — bot giy');
      expect(label(OutfitReason.highUv), 'UV 8 — güneş kremi sür');
      expect(
        label(OutfitReason.windy),
        'Rüzgar 35 km/sa — daha serin hissedilir',
      );
      expect(
        label(OutfitReason.bigTemperatureSwing),
        'Gün içinde 9° – 21° — kat kat giyin',
      );
      expect(
        label(OutfitReason.cool),
        'Hissedilen 12° — üstüne ince bir şey al',
      );
      expect(
        label(OutfitReason.feelsColdPreference),
        'Tercihine göre biraz daha kalın önerdik',
      );
      expect(
        label(OutfitReason.feelsWarmPreference),
        'Tercihine göre biraz daha ince önerdik',
      );
    });

    test('the engine and the fixture agree with what the tests assume', () {
      // Guards the bundles above: the band edge the sensitivity test sits on.
      expect(
        recommendOutfit(
          const OutfitInput(
            apparentTemperature: 11,
            temperatureMin: 3,
            temperatureMax: 7,
            precipitationProbability: 0,
            isSnow: false,
            windSpeed: 2,
            uvIndex: 1,
            sensitivity: ThermalSensitivity.feelsCold,
          ),
        ).reasons,
        [OutfitReason.cold, OutfitReason.feelsColdPreference],
      );
    });
  });
}
