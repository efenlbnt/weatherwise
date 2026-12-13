import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weatherwise/features/weather/presentation/background/background_loop.dart';
import 'package:weatherwise/features/weather/presentation/background/lightning_painter.dart';

class _MockCanvas extends Mock implements Canvas;

void main() {
  setUpAll(() {
    registerFallbackValue(Rect.zero);
    registerFallbackValue(Paint());
  });

  const size = Size(100, 200);
  const color = Color(0xFFFFFFFF);

  /// Paints the loop at [seconds] and returns what was drawn.
  Canvas paintAt(double seconds) {
    final canvas = _MockCanvas();
    LightningPainter(
      animation: AlwaysStoppedAnimation(seconds / backgroundLoopSeconds),
      color: color,
    ).paint(canvas, size);
    return canvas;
  }

  group('strengthAt', () {
    test('is 0 between flashes', () {
      expect(LightningPainter.strengthAt(0), 0);
      expect(LightningPainter.strengthAt(20), 0);
    });

    test('peaks in the middle of a flash and fades at its ends', () {
      const start = 14.0;
      expect(
        LightningPainter.strengthAt(start + LightningPainter.flashLength / 2),
        closeTo(1, 1e-9),
      );
      expect(LightningPainter.strengthAt(start), 0);
      expect(
        LightningPainter.strengthAt(start + LightningPainter.flashLength),
        0,
      );
    });
  });

  group('paint', () {
    test('draws nothing between flashes', () {
      final canvas = paintAt(20);

      verifyNever(() => canvas.drawRect(any(), any()));
    });

    test('flashes over the whole area, fainter than the color itself', () {
      final canvas = paintAt(14 + LightningPainter.flashLength / 2);

      final paint =
          verify(() => canvas.drawRect(Offset.zero & size, captureAny()))
                  .captured
                  .single
              as Paint;
      expect(paint.color.a, greaterThan(0));
      expect(paint.color.a, lessThan(color.a));
    });
  });
}
