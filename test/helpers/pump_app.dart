import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

extension PumpApp on WidgetTester {
  /// Pumps [body] inside a localized (English) [MaterialApp] and [Scaffold].
  Future<void> pumpApp(Widget body) => pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(body: body),
    ),
  );
}
