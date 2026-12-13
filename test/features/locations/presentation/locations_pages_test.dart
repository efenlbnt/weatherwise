import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/error/result.dart';
import 'package:weatherwise/features/locations/data/locations_providers.dart';
import 'package:weatherwise/features/locations/presentation/city_search_page.dart';
import 'package:weatherwise/features/locations/presentation/locations_controller.dart';
import 'package:weatherwise/features/locations/presentation/saved_locations_page.dart';
import 'package:weatherwise/features/weather/data/weather_providers.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/locations.dart';

void main() {
  late FakeLocationService service;
  late FakeSavedLocationsRepository repository;
  late FakeWeatherRepository weather;
  late ProviderContainer container;

  /// Pumps [initial] inside a router with stub `/` and the two pages.
  Future<void> pumpPage(
    WidgetTester tester, {
    required String initial,
    Result<Location> current = const Success(devicePosition),
    List<Location> saved = const [],
    List<Location> searchResults = const [],
    Exception? loadError,
  }) async {
    service = FakeLocationService(current);
    repository = FakeSavedLocationsRepository(saved)..loadError = loadError;
    weather = FakeWeatherRepository(results: searchResults);
    container = ProviderContainer.test(
      overrides: [
        locationServiceProvider.overrideWithValue(service),
        savedLocationsRepositoryProvider.overrideWithValue(repository),
        weatherRepositoryProvider.overrideWithValue(weather),
      ],
    );
    final router = GoRouter(
      initialLocation: initial,
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('home')),
        GoRoute(
          path: '/locations',
          builder: (_, _) => const SavedLocationsPage(),
          routes: [
            GoRoute(path: 'search', builder: (_, _) => const CitySearchPage()),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('SavedLocationsPage', () {
    testWidgets('lists the saved cities and the current location', (
      tester,
    ) async {
      await pumpPage(tester, initial: '/locations', saved: [istanbul]);

      expect(find.text('Current location'), findsOneWidget);
      expect(find.text('Istanbul'), findsOneWidget);
    });

    testWidgets('picking the current location selects it and goes home', (
      tester,
    ) async {
      await pumpPage(tester, initial: '/locations', saved: [istanbul]);

      await tester.tap(find.text('Current location'));
      await tester.pumpAndSettle();

      expect(find.text('home'), findsOneWidget);
      expect(container.read(selectedLocationProvider), devicePosition);
    });

    testWidgets('picking a saved city selects it and goes home', (
      tester,
    ) async {
      await pumpPage(tester, initial: '/locations', saved: [istanbul, ankara]);

      await tester.tap(find.text('Ankara'));
      await tester.pumpAndSettle();

      expect(find.text('home'), findsOneWidget);
      expect(container.read(selectedLocationProvider), ankara);
    });

    testWidgets('the add button opens the city search', (tester) async {
      await pumpPage(tester, initial: '/locations');

      await tester.tap(find.text('Add city'));
      await tester.pumpAndSettle();

      expect(find.text('Type a city name to find it'), findsOneWidget);
    });

    testWidgets('shows a spinner while the location is being found', (
      tester,
    ) async {
      await pumpPage(tester, initial: '/locations');
      container.invalidate(currentLocationProvider);
      await tester.pump();

      expect(find.text('Finding your location…'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    const messages = <(AppFailure, String)>[
      (LocationPermissionDeniedFailure(), "Location access isn't allowed"),
      (
        LocationPermissionDeniedForeverFailure(),
        "Location access isn't allowed",
      ),
      (LocationServiceDisabledFailure(), 'Location services are turned off'),
      (UnknownFailure(), "Couldn't get your location"),
    ];
    for (final (failure, message) in messages) {
      testWidgets('${failure.runtimeType} shows "$message" and retrying asks '
          'again', (tester) async {
        await pumpPage(
          tester,
          initial: '/locations',
          current: Failure(failure),
        );

        expect(find.text(message), findsOneWidget);
        expect(service.calls, 1);

        service.result = const Success(devicePosition);
        await tester.tap(find.text('Try again'));
        await tester.pumpAndSettle();

        expect(service.calls, 2);
        expect(find.text('Current location'), findsOneWidget);
      });
    }

    testWidgets('a saved list that cannot load shows an error and retrying '
        'reloads it', (tester) async {
      await pumpPage(
        tester,
        initial: '/locations',
        saved: [istanbul],
        loadError: Exception('disk'),
      );

      expect(find.text("Couldn't load your cities"), findsOneWidget);

      repository.loadError = null;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text("Couldn't load your cities"), findsNothing);
      expect(find.text('Istanbul'), findsOneWidget);
    });
  });

  group('CitySearchPage', () {
    Future<void> searchAndAdd(WidgetTester tester) async {
      await tester.enterText(find.byType(TextField), 'ank');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add Ankara'));
      await tester.pumpAndSettle();
    }

    testWidgets('adding a result saves it and confirms', (tester) async {
      await pumpPage(
        tester,
        initial: '/locations/search',
        searchResults: [ankara],
      );

      await searchAndAdd(tester);

      expect(repository.stored, [ankara]);
      expect(find.text('Ankara added'), findsOneWidget);
    });

    testWidgets('a city that cannot be saved shows the generic error', (
      tester,
    ) async {
      await pumpPage(
        tester,
        initial: '/locations/search',
        searchResults: [ankara],
      );
      repository.saveError = Exception('disk full');

      await searchAndAdd(tester);

      expect(repository.stored, isEmpty);
      expect(
        find.text('Something went wrong. Please try again.'),
        findsOneWidget,
      );
    });
  });
}
