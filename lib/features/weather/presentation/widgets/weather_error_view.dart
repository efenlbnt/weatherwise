import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/core/error/app_failure.dart';
import 'package:weatherwise/core/widgets/message_view.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

/// What to tell the user about a forecast that could not be loaded.
String weatherFailureMessage(AppLocalizations l10n, AppFailure failure) =>
    switch (failure) {
      NetworkFailure() => l10n.errorNetwork,
      ServerFailure() => l10n.errorServer,
      _ => l10n.errorGeneric,
    };

/// Shown instead of the forecast when it could not be loaded.
class WeatherErrorView extends StatelessWidget {
  const new({required this.failure, required this.onRetry, super.key});

  final AppFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final icon = switch (failure) {
      NetworkFailure() => Icons.wifi_off,
      ServerFailure() => Icons.cloud_off,
      _ => Icons.error_outline,
    };

    return MessageView(
      icon: icon,
      title: l10n.weatherErrorTitle,
      body: weatherFailureMessage(l10n, failure),
      action: FilledButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
        label: Text(l10n.retry),
      ),
    );
  }
}
