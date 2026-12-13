import 'dart:async';

import 'package:alchemist/alchemist.dart';

/// Golden tests use the CI renderer only (text drawn as blocks), so the
/// same images pass on macOS and on the Ubuntu runner.
Future<void> testExecutable(FutureOr<void> Function() testMain) {
  return AlchemistConfig.runWithConfig(
    config: const AlchemistConfig(
      platformGoldensConfig: PlatformGoldensConfig(enabled: false),
    ),
    run: () async {
      await testMain();
    },
  );
}
