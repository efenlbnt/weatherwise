import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/outfit/domain/outfit_item.dart';
import 'package:weatherwise/features/outfit/presentation/outfit_labels.dart';

/// The picture of [item] on a tinted tile. Decorative: whoever shows it also
/// says the name of the item.
class OutfitItemBadge extends StatelessWidget {
  const new({required this.item, super.key});

  static const size = 44.0;

  final OutfitItem item;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        // The tile has a fixed size, so the emoji does not grow with the text.
        child: Text(
          outfitItemEmoji(item),
          style: const TextStyle(fontSize: 24, height: 1),
          textScaler: TextScaler.noScaling,
        ),
      ),
    );
  }
}
