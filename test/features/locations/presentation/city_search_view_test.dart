import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/presentation/city_search_view.dart';
import 'package:weatherwise/features/weather/domain/location.dart';

import '../../../helpers/locations.dart';
import '../../../helpers/pump_app.dart';

typedef _Search = Future<Result<List<Location>>> Function(String query);

const _debounce = Duration(milliseconds: 350);

void main() {
  late List<String> queries;
  late List<Location> added;

  setUp(() {
    queries = [];
    added = [];
  });

  Future<void> pumpView(
    WidgetTester tester, {
    required _Search onSearch,
    Set<int> savedIds = const {},
  }) => tester.pumpApp(
    CitySearchView(
      onSearch: (query) {
        queries.add(query);
        return onSearch(query);
      },
      onAdd: added.add,
      savedIds: savedIds,
    ),
  );

  /// Types [text] and waits until the debounced search has answered.
  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(_debounce);
    await tester.pump();
  }

  testWidgets('shows the prompt and does not search before anything is '
      'typed', (tester) async {
    await pumpView(tester, onSearch: (_) async => const Success([]));
    await tester.pump(_debounce);

    expect(find.text('Type a city name to find it'), findsOneWidget);
    expect(queries, isEmpty);
  });

  group('debounce', () {
    testWidgets('searches only after the pause, showing a spinner '
        'meanwhile', (tester) async {
      await pumpView(tester, onSearch: (_) async => const Success([istanbul]));

      await tester.enterText(find.byType(TextField), 'ist');
      await tester.pump(_debounce - const Duration(milliseconds: 1));

      expect(queries, isEmpty);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();

      expect(queries, ['ist']);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Istanbul'), findsOneWidget);
    });

    testWidgets('searches once for the last text when typing '
        'continues', (tester) async {
      await pumpView(tester, onSearch: (_) async => const Success([istanbul]));

      for (final text in ['i', 'is', 'ist']) {
        await tester.enterText(find.byType(TextField), text);
        await tester.pump(const Duration(milliseconds: 200));
      }
      await tester.pump(_debounce);

      expect(queries, ['ist']);
    });

    testWidgets('trims the query and ignores whitespace-only '
        'changes', (tester) async {
      await pumpView(tester, onSearch: (_) async => const Success([istanbul]));

      await search(tester, '  ist ');
      expect(queries, ['ist']);

      await search(tester, 'ist  ');
      expect(queries, ['ist']);
    });

    testWidgets('does not search for blank text', (tester) async {
      await pumpView(tester, onSearch: (_) async => const Success([]));

      await search(tester, '   ');

      expect(queries, isEmpty);
      expect(find.text('Type a city name to find it'), findsOneWidget);
    });

    testWidgets('clearing the field cancels the pending search and brings '
        'the prompt back', (tester) async {
      await pumpView(tester, onSearch: (_) async => const Success([istanbul]));

      await tester.enterText(find.byType(TextField), 'ist');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump(_debounce);

      expect(queries, isEmpty);
      expect(find.text('Type a city name to find it'), findsOneWidget);
      expect(find.byTooltip('Clear search'), findsNothing);
    });
  });

  group('results', () {
    testWidgets('lists every result with its region line', (tester) async {
      await pumpView(
        tester,
        onSearch: (_) async => const Success([istanbul, ankara, izmir]),
      );

      await search(tester, 'i');

      expect(find.byType(ListTile), findsNWidgets(3));
      expect(find.text('Istanbul'), findsOneWidget);
      expect(find.text('Istanbul, Türkiye'), findsOneWidget);
      expect(find.text('Ankara'), findsOneWidget);
      expect(find.text('Türkiye'), findsOneWidget);
      expect(find.text('Izmir'), findsOneWidget);
    });

    testWidgets('the add button reports the tapped location', (tester) async {
      await pumpView(
        tester,
        onSearch: (_) async => const Success([istanbul, ankara]),
      );
      await search(tester, 'a');

      await tester.tap(find.byTooltip('Add Ankara'));

      expect(added, [ankara]);
    });

    testWidgets('an already saved location cannot be added '
        'again', (tester) async {
      await pumpView(
        tester,
        onSearch: (_) async => const Success([istanbul, ankara]),
        savedIds: {istanbul.id},
      );
      await search(tester, 'a');

      expect(find.byTooltip('Add Istanbul'), findsNothing);
      final saved = find.ancestor(
        of: find.byTooltip('Istanbul is already saved'),
        matching: find.byType(IconButton),
      );
      expect(tester.widget<IconButton>(saved).onPressed, isNull);

      await tester.tap(
        find.byTooltip('Istanbul is already saved'),
        warnIfMissed: false,
      );
      expect(added, isEmpty);
      // The other result is unaffected.
      expect(find.byTooltip('Add Ankara'), findsOneWidget);
    });

    testWidgets('says so when nothing matches', (tester) async {
      await pumpView(tester, onSearch: (_) async => const Success([]));

      await search(tester, 'qqq');

      expect(find.text('No cities found for “qqq”'), findsOneWidget);
      expect(find.byType(ListTile), findsNothing);
    });
  });

  group('errors', () {
    testWidgets('a network failure shows the connection message', (
      tester,
    ) async {
      await pumpView(
        tester,
        onSearch: (_) async => const Failure(NetworkFailure()),
      );

      await search(tester, 'ist');

      expect(find.text("Couldn't search for cities"), findsOneWidget);
      expect(
        find.text('Check your internet connection and try again.'),
        findsOneWidget,
      );
    });

    testWidgets('any other failure shows the generic message', (tester) async {
      await pumpView(
        tester,
        onSearch: (_) async => const Failure(ServerFailure()),
      );

      await search(tester, 'ist');

      expect(find.text("Couldn't search for cities"), findsOneWidget);
      expect(
        find.text('Something went wrong. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('try again repeats the same query without waiting', (
      tester,
    ) async {
      var fail = true;
      await pumpView(
        tester,
        onSearch: (_) async =>
            fail ? const Failure(NetworkFailure()) : const Success([istanbul]),
      );
      await search(tester, 'ist');

      fail = false;
      await tester.tap(find.text('Try again'));
      await tester.pump();
      await tester.pump();

      expect(queries, ['ist', 'ist']);
      expect(find.text("Couldn't search for cities"), findsNothing);
      expect(find.text('Istanbul'), findsOneWidget);
    });
  });

  group('out-of-order responses', () {
    testWidgets('a slow answer to an older query is ignored', (tester) async {
      final responses = {
        'a': Completer<Result<List<Location>>>(),
        'ab': Completer<Result<List<Location>>>(),
      };
      await pumpView(tester, onSearch: (query) => responses[query]!.future);

      await tester.enterText(find.byType(TextField), 'a');
      await tester.pump(_debounce);
      await tester.enterText(find.byType(TextField), 'ab');
      await tester.pump(_debounce);
      expect(queries, ['a', 'ab']);

      responses['ab']!.complete(const Success([ankara]));
      await tester.pump();
      expect(find.text('Ankara'), findsOneWidget);

      responses['a']!.complete(const Success([istanbul]));
      await tester.pump();

      expect(find.text('Ankara'), findsOneWidget);
      expect(find.text('Istanbul'), findsNothing);
    });

    testWidgets('an answer arriving while newer text is still being debounced '
        'is ignored', (tester) async {
      final first = Completer<Result<List<Location>>>();
      await pumpView(tester, onSearch: (_) => first.future);

      await tester.enterText(find.byType(TextField), 'a');
      await tester.pump(_debounce);
      await tester.enterText(find.byType(TextField), 'ab');
      await tester.pump(const Duration(milliseconds: 100));

      first.complete(const Success([istanbul]));
      await tester.pump();

      expect(find.text('Istanbul'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Let the pending debounce timer fire before the test ends.
      await tester.pump(_debounce);
    });

    testWidgets('an answer arriving after the field is cleared is '
        'ignored', (tester) async {
      final response = Completer<Result<List<Location>>>();
      await pumpView(tester, onSearch: (_) => response.future);

      await tester.enterText(find.byType(TextField), 'a');
      await tester.pump(_debounce);
      await tester.enterText(find.byType(TextField), '');
      await tester.pump();

      response.complete(const Success([istanbul]));
      await tester.pump();

      expect(find.text('Istanbul'), findsNothing);
      expect(find.text('Type a city name to find it'), findsOneWidget);
    });
  });
}
