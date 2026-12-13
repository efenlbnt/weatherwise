import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

/// One calm line saying how old the weather on screen is; when [isOffline],
/// also that it is a stored forecast the network could not renew.
///
/// The text is computed on build: it moves on with the next redraw.
class LastUpdatedIndicator extends StatelessWidget {
  const new({
    required this.fetchedAt,
    required this.isOffline,
    this.now = DateTime.now,
    super.key,
  });

  /// The real moment the weather was fetched.
  final DateTime fetchedAt;

  final bool isOffline;

  /// The clock; replaceable to test the relative time.
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final age = now().difference(fetchedAt);
    final updated = switch (age) {
      Duration(inMinutes: < 1) => l10n.lastUpdatedJustNow,
      Duration(inMinutes: final minutes, inHours: < 1) =>
        l10n.lastUpdatedMinutes(minutes),
      Duration(inHours: final hours, inDays: < 1) => l10n.lastUpdatedHours(
        hours,
      ),
      Duration(inDays: final days) => l10n.lastUpdatedDays(days),
    };
    final text = isOffline ? l10n.lastUpdatedOffline(updated) : updated;
    final color = isOffline
        ? theme.colorScheme.error
        : theme.colorScheme.onSurfaceVariant;

    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isOffline) ...[
            Icon(Icons.cloud_off, size: 16, color: color),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(color: color),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
