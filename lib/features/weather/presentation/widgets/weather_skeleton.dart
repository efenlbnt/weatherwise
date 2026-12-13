import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_details_grid.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

/// Placeholder with the shape of the weather screen, shown while it loads.
///
/// Like the sections it stands in for, it does not scroll on its own.
class WeatherSkeleton extends StatefulWidget {
  const new({super.key});

  @override
  State<WeatherSkeleton> createState() => _WeatherSkeletonState();
}

class _WeatherSkeletonState extends State<WeatherSkeleton>
    with SingleTickerProviderStateMixin {
  static const _spacing = 12.0;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    value: 1,
  );
  late final Animation<double> _opacity = Tween<double>(
    begin: 0.45,
    end: 1,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 1;
    } else if (!_controller.isAnimating) {
      // Discarded on purpose: the ticker future only completes on dispose.
      _controller.repeat(reverse: true).ignore();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).weatherLoading,
      liveRegion: true,
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: _opacity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Location, temperature, condition.
              const _Bone(width: 140, height: 24),
              const SizedBox(height: 12),
              const _Bone(width: 120, height: 72),
              const SizedBox(height: 12),
              const _Bone(width: 180, height: 20),
              const SizedBox(height: 24),
              // Hourly forecast.
              const _Bone(height: 220),
              const SizedBox(height: _spacing),
              // Detail cards.
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = detailsGridColumns(constraints.maxWidth);
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: _spacing,
                    children: [
                      for (var start = 0; start < 6; start += columns)
                        Row(
                          spacing: _spacing,
                          children: [
                            for (var i = start; i < start + columns; i++)
                              Expanded(
                                child: i < 6
                                    ? const _Bone(height: 88)
                                    : const SizedBox.shrink(),
                              ),
                          ],
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: _spacing),
              // Daily forecast.
              const _Bone(height: 340),
            ],
          ),
        ),
      ),
    );
  }
}

/// A rounded block in the card color; fills the width unless [width] is set.
class _Bone extends StatelessWidget {
  const new({required this.height, this.width});

  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: ShapeDecoration(
        color: theme.cardTheme.color ?? theme.colorScheme.surfaceContainerHigh,
        shape:
            theme.cardTheme.shape ??
            const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
      ),
    );
  }
}
