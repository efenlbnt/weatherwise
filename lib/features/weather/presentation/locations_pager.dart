import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/weather/domain/location.dart';
import 'package:weatherwise/l10n/generated/app_localizations.dart';

/// One page per location, swiped sideways, with dots underneath when there
/// is more than one.
///
/// The page on screen always follows [selected]; a swipe or a tap on a dot
/// reports the new location through [onSelected] and waits for it to come
/// back as [selected].
class LocationsPager extends StatefulWidget {
  const new({
    required this.locations,
    required this.selected,
    required this.onSelected,
    required this.pageBuilder,
    super.key,
  });

  /// Must not be empty.
  final List<Location> locations;
  final Location selected;
  final ValueChanged<Location> onSelected;
  final Widget Function(BuildContext context, Location location) pageBuilder;

  @override
  State<LocationsPager> createState() => _LocationsPagerState();
}

class _LocationsPagerState extends State<LocationsPager> {
  late final PageController _controller = PageController(
    initialPage: _selectedIndex,
  );

  /// The first page when [LocationsPager.selected] is not in the list.
  int get _selectedIndex {
    final index = widget.locations.indexWhere(
      (location) => location.id == widget.selected.id,
    );
    return index < 0 ? 0 : index;
  }

  @override
  void didUpdateWidget(LocationsPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Another selection, or the same one at another place in a changed list.
    // A swipe never gets here: its page is the selected one already.
    if (_controller.hasClients && _controller.page?.round() != _selectedIndex) {
      _controller.jumpToPage(_selectedIndex);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    if (index >= widget.locations.length) return;
    final location = widget.locations[index];
    if (location.id != widget.selected.id) widget.onSelected(location);
  }

  void _onDotSelected(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      // Comes back as the selection, which jumps to its page.
      widget.onSelected(widget.locations[index]);
    } else {
      // Reports every page it passes, the last one being the target.
      _controller.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locations = widget.locations;

    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _controller,
            // Keeps the neighbors built, so a swipe lands on a loaded page.
            allowImplicitScrolling: true,
            onPageChanged: _onPageChanged,
            itemCount: locations.length,
            itemBuilder: (context, index) => KeyedSubtree(
              key: ValueKey(locations[index].id),
              child: widget.pageBuilder(context, locations[index]),
            ),
          ),
        ),
        if (locations.length > 1)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: PageIndicator(
              labels: [
                for (final location in locations)
                  l10n.homePageIndicatorShow(
                    location.isCurrent ? l10n.currentLocation : location.name,
                  ),
              ],
              index: _selectedIndex,
              onSelected: _onDotSelected,
            ),
          ),
      ],
    );
  }
}

/// A row of dots, one per entry of [labels], the one at [index] highlighted.
/// A tap on a dot reports its index through [onSelected].
class PageIndicator extends StatelessWidget {
  const new({
    required this.labels,
    required this.index,
    required this.onSelected,
    super.key,
  });

  /// What each dot is called by a screen reader.
  final List<String> labels;
  final int index;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      container: true,
      label: AppLocalizations.of(context)
          .homePageIndicator(index + 1, labels.length),
      // Shrinks rather than overflowing when there are many locations.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < labels.length; i++)
              Semantics(
                container: true,
                button: true,
                selected: i == index,
                label: labels[i],
                child: InkWell(
                  onTap: () => onSelected(i),
                  customBorder: const StadiumBorder(),
                  // The dot stays small; the area around it takes the tap.
                  child: SizedBox(
                    width: 40,
                    height: 48,
                    child: Center(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: i == index ? 20 : 8,
                        height: 8,
                        decoration: ShapeDecoration(
                          color: i == index
                              ? colorScheme.primary
                              : colorScheme.outline,
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
