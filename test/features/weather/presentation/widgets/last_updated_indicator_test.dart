import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/weather/presentation/widgets/last_updated_indicator.dart';

import '../../../../helpers/pump_app.dart';

final _now = DateTime.utc(2026, 12, 13, 12);

void main() {
  Future<void> pumpIndicator(
    WidgetTester tester,
    Duration age, {
    bool isOffline = false,
    Locale locale = const Locale('en'),
  }) => tester.pumpApp(
    LastUpdatedIndicator(
      fetchedAt: _now.subtract(age),
      isOffline: isOffline,
      now: () => _now,
    ),
    locale: locale,
  );

  group('relative time', () {
    const cases = <(Duration, String, String)>[
      (Duration(seconds: 59), 'just now', 'az önce'),
      (Duration(minutes: 1), '1 minute ago', '1 dakika önce'),
      (Duration(minutes: 59), '59 minutes ago', '59 dakika önce'),
      (Duration(hours: 1), '1 hour ago', '1 saat önce'),
      (Duration(hours: 23), '23 hours ago', '23 saat önce'),
      (Duration(days: 1), '1 day ago', '1 gün önce'),
      (Duration(days: 3), '3 days ago', '3 gün önce'),
      (Duration(seconds: -30), 'just now', 'az önce'),
    ];

    for (final (age, en, tr) in cases) {
      testWidgets('$age in English and Turkish', (tester) async {
        await pumpIndicator(tester, age);
        expect(find.text('Last updated: $en'), findsOneWidget);

        await pumpIndicator(tester, age, locale: const Locale('tr'));
        await tester.pump();
        expect(find.text('Son güncelleme: $tr'), findsOneWidget);
      });
    }
  });

  group('offline', () {
    testWidgets('says so with an icon, only when offline', (tester) async {
      await pumpIndicator(tester, const Duration(hours: 2));
      expect(find.text('Last updated: 2 hours ago'), findsOneWidget);
      expect(find.byIcon(Icons.cloud_off), findsNothing);

      await pumpIndicator(tester, const Duration(hours: 2), isOffline: true);
      expect(find.text('Last updated: 2 hours ago · offline'), findsOneWidget);
      expect(find.byIcon(Icons.cloud_off), findsOneWidget);
    });

    testWidgets('says so in Turkish', (tester) async {
      await pumpIndicator(
        tester,
        const Duration(hours: 2),
        isOffline: true,
        locale: const Locale('tr'),
      );
      expect(
        find.text('Son güncelleme: 2 saat önce · çevrimdışı'),
        findsOneWidget,
      );
    });

    testWidgets('has a full sentence as its semantics label', (tester) async {
      await pumpIndicator(tester, const Duration(minutes: 5), isOffline: true);
      expect(
        find.bySemanticsLabel('Last updated: 5 minutes ago · offline'),
        findsOneWidget,
      );
    });
  });

  testWidgets('does not overflow at 320 px and text scale 1.5', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpIndicator(tester, const Duration(days: 12), isOffline: true);

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.cloud_off), findsOneWidget);
  });
}
