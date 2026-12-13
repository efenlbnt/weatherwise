import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:weatherwise/features/weather/presentation/home_page.dart';

part 'router.g.dart';

@riverpod
GoRouter router(Ref ref) {
  final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (context, state) => const HomePage())],
  );
  ref.onDispose(router.dispose);
  return router;
}
