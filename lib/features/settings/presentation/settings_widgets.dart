import 'package:material_ui/material_ui.dart';

/// Heading of a group of settings.
class SettingsSection extends StatelessWidget {
  const new({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

/// A question with the options to pick one from, as a radio list.
class ChoiceGroup<T> extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
    this.hint,
    this.showTitle = true,
    super.key,
  });

  /// Names the group for screen readers, and is shown unless [showTitle] is
  /// off (when a section heading right above already says it).
  final String title;
  final bool showTitle;
  final String? hint;
  final T value;

  /// The values to choose from, each with its label.
  final List<(T, String)> options;
  final void Function(T value) onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      container: true,
      label: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showTitle)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: ExcludeSemantics(
                child: Text(title, style: theme.textTheme.titleMedium),
              ),
            ),
          if (hint case final hint?)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Text(
                hint,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          RadioGroup<T>(
            groupValue: value,
            onChanged: (picked) {
              // `null` is a valid choice too (the device language).
              if (picked is T) onChanged(picked);
            },
            child: Column(
              children: [
                for (final (option, label) in options)
                  RadioListTile<T>(value: option, title: Text(label)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The app's name and version, where its code is and whom the weather data
/// comes from.
class AboutBlock extends StatelessWidget {
  const new({
    required this.appName,
    required this.version,
    required this.sourceCodeLabel,
    required this.repositoryUrl,
    required this.dataSourceTitle,
    required this.attribution,
    required this.license,
    required this.dataSourceUrl,
    super.key,
  });

  final String appName;
  final String version;
  final String sourceCodeLabel;
  final String repositoryUrl;
  final String dataSourceTitle;
  final String attribution;
  final String license;
  final String dataSourceUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final muted = textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(appName, style: textTheme.titleMedium),
          Text(version, style: muted),
          const SizedBox(height: 16),
          Text(sourceCodeLabel, style: textTheme.titleSmall),
          SelectableText(repositoryUrl, style: textTheme.bodyLarge),
          const SizedBox(height: 16),
          Text(dataSourceTitle, style: textTheme.titleSmall),
          Text(attribution, style: textTheme.bodyLarge),
          Text(license, style: muted),
          SelectableText(dataSourceUrl, style: textTheme.bodyLarge),
        ],
      ),
    );
  }
}
