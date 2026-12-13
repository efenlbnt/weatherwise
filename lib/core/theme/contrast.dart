import 'package:material_ui/material_ui.dart';

/// WCAG 2.x contrast ratio between two opaque colors, from 1 (identical) to
/// 21 (black on white). Body text needs at least 4.5.
double contrastRatio(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  final lighter = first > second ? first : second;
  final darker = first > second ? second : first;
  return (lighter + 0.05) / (darker + 0.05);
}
