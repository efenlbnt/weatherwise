import 'package:weatherwise/features/outfit/domain/outfit_item.dart';
import 'package:weatherwise/features/outfit/domain/outfit_reason.dart';

/// What to wear, layer by layer, and why.
class OutfitRecommendation {
  const new({
    required this.top,
    required this.bottom,
    required this.outerwear,
    required this.footwear,
    required this.accessories,
    required this.reasons,
  });

  final OutfitItem top;
  final OutfitItem bottom;

  /// `null` when no outer layer is needed.
  final OutfitItem? outerwear;
  final OutfitItem footwear;

  /// No duplicates, in [OutfitItem] declaration order.
  final List<OutfitItem> accessories;

  /// Never empty, no duplicates, most important first ([OutfitReason]
  /// declaration order). The first one is the short reason shown on the card.
  final List<OutfitReason> reasons;
}
