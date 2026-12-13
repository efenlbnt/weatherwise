// One-off script that renders the app icon PNGs into `assets/icon/`.
//
// It lives outside `test/` so the normal `flutter test` run skips it. Run it
// by hand (from the project root) when the icon design changes:
//
//   flutter test tool/generate_app_icon_test.dart
//
// then regenerate the platform icons and splash:
//
//   dart run flutter_launcher_icons
//   dart run flutter_native_splash:create
// After the splash command, re-add the `MutationObserver` block to the
// splash script in web/index.html (the tool rewrites that script).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weatherwise/features/weather/domain/weather_condition.dart';
import 'package:weatherwise/features/weather/presentation/widgets/weather_icon.dart';

const _size = 1024.0;

/// Sky colors of the clear day palette in `weather_palette.dart`.
const _skyTop = Color(0xFF4FA6EE);
const _skyBottom = Color(0xFF8CCBF8);

Future<void> _write(String path, {required bool withBackground}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  if (withBackground) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, _size, _size),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_skyTop, _skyBottom],
        ).createShader(const Rect.fromLTWH(0, 0, _size, _size)),
    );
  }
  // The artwork (sun and cloud) fills 640 px of the glyph square, which stays
  // inside the 66% safe zone of an Android adaptive icon. It sits up and to the
  // left of the 24x24 canvas, so the square is shifted to center the artwork.
  const glyph = 640.0;
  canvas
    ..translate((_size - glyph) / 2 + 51, (_size - glyph) / 2 + 58)
    ..save();
  WeatherIconPainter(
    condition: WeatherCondition.partlyCloudy,
    isDay: true,
    color: const Color(0xFFFFFFFF),
  ).paint(canvas, const Size(glyph, glyph));
  canvas.restore();

  final image = await recorder.endRecording().toImage(1024, 1024);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  test('render app icon', () async {
    Directory('assets/icon').createSync(recursive: true);
    await _write('assets/icon/app_icon.png', withBackground: true);
    await _write('assets/icon/app_icon_foreground.png', withBackground: false);
  });
}
