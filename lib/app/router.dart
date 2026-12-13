import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:weatherwise/features/locations/presentation/city_search_page.dart';
import 'package:weatherwise/features/locations/presentation/saved_locations_page.dart';
import 'package:weatherwise/features/settings/presentation/settings_page.dart';
import 'package:weatherwise/features/weather/presentation/home_page.dart';

part 'router.g.dart';

@riverpod
GoRouter router(Ref ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomePage(),
        routes: [
          GoRoute(
            path: 'locations',
            builder: (context, state) => const SavedLocationsPage(),
            routes: [
              GoRoute(
                path: 'search',
                builder: (context, state) => const CitySearchPage(),
              ),
            ],
          ),
          GoRoute(
            path: 'settings',
            builder: (context, state) => const SettingsPage(),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
