// Generates Tictac's launcher icon and splash assets from a vector painter,
// so the checkmark/clock mark stays original, crisp, and reproducible.
//
// Run from the repo root:
//   flutter test tool/generate_launcher_icons.dart
//
// Outputs:
//   android/app/src/main/res/mipmap-*/ic_launcher.png              (legacy)
//   android/app/src/main/res/mipmap-*/ic_launcher_foreground.png   (adaptive)
//   android/app/src/main/res/drawable/splash_mark.png              (splash)
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'tictac_mark.dart';

Future<Uint8List> render(int px, void Function(Canvas, Size) paint) async {
  final recorder = ui.PictureRecorder();
  paint(Canvas(recorder), Size.square(px.toDouble()));
  final image = await recorder.endRecording().toImage(px, px);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

void write(String path, Uint8List bytes) {
  File(path).writeAsBytesSync(bytes, flush: true);
  stdout.writeln('wrote $path (${bytes.length} bytes)');
}

void main() {
  test('generates launcher icon and splash assets', () async {
    const legacy = {
      'mdpi': 48,
      'hdpi': 72,
      'xhdpi': 96,
      'xxhdpi': 144,
      'xxxhdpi': 192,
    };
    for (final MapEntry(key: density, value: px) in legacy.entries) {
      write(
        'android/app/src/main/res/mipmap-$density/ic_launcher.png',
        await render(px, paintLauncherIcon),
      );
    }

    // Adaptive-icon foreground: 108 dp canvas, mark inside the 66 dp safe zone.
    const foreground = {
      'mdpi': 108,
      'hdpi': 162,
      'xhdpi': 216,
      'xxhdpi': 324,
      'xxxhdpi': 432,
    };
    for (final MapEntry(key: density, value: px) in foreground.entries) {
      write(
        'android/app/src/main/res/mipmap-$density/ic_launcher_foreground.png',
        await render(px, paintAdaptiveForeground),
      );
    }

    write(
      'android/app/src/main/res/drawable/splash_mark.png',
      await render(432, paintAdaptiveForeground),
    );
  });
}
