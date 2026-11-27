// Generates the original checkmark/clock launcher icons for every Android
// mipmap density.
//
// The mark fuses a clock face (circle) with a checkmark whose two arms read as
// clock hands: a warm, text-free identity built from the product palette.
//
// Run with: `dart run tool/generate_icons.dart`
import 'dart:io';

import 'package:image/image.dart' as img;

final _orange = img.ColorRgba8(0xFF, 0x8A, 0x3D, 0xFF); // #FF8A3D
final _white = img.ColorRgba8(0xFF, 0xFF, 0xFF, 0xFF); // #FFFFFF
final _ink = img.ColorRgba8(0x3E, 0x2F, 0x28, 0xFF); // #3E2F28
final _peach = img.ColorRgba8(0xFF, 0xB4, 0x7F, 0xFF); // #FFB47F

void main() {
  const densities = {
    'mdpi': 48,
    'hdpi': 72,
    'xhdpi': 96,
    'xxhdpi': 144,
    'xxxhdpi': 192,
  };

  for (final entry in densities.entries) {
    final icon = _drawIcon(entry.value);
    final file = File(
      'android/app/src/main/res/mipmap-${entry.key}/ic_launcher.png',
    );
    file.writeAsBytesSync(img.encodePng(icon));
    stdout.writeln('wrote mipmap-${entry.key} (${entry.value}px)');
  }

  // A matching mark for the native splash, drawn on a transparent canvas and
  // centered over the cream splash background.
  final splash = _drawSplashMark(216);
  File('android/app/src/main/res/drawable/launch_image.png')
      .writeAsBytesSync(img.encodePng(splash));
  stdout.writeln('wrote drawable/launch_image.png (216px)');
}

img.Image _drawIcon(int s) {
  final image = img.Image(width: s, height: s, numChannels: 4);
  img.fill(image, color: _orange);

  final cx = s / 2;
  final cy = s / 2;
  final faceRadius = (0.34 * s).round();

  // Clock face.
  img.fillCircle(
    image,
    x: cx.round(),
    y: cy.round(),
    radius: faceRadius,
    color: _white,
    antialias: true,
  );

  // Clock ticks (12, 3, 6, 9) in peach, just inside the face.
  final tickR = 0.27 * s;
  final tickHalf = 0.045 * s;
  final tickThickness = (0.028 * s).clamp(1, 6).round();
  for (final (dx, dy) in const [
    (0.0, -1.0),
    (1.0, 0.0),
    (0.0, 1.0),
    (-1.0, 0.0),
  ]) {
    final mx = cx + dx * tickR;
    final my = cy + dy * tickR;
    img.drawLine(
      image,
      x1: (mx - tickHalf).round(),
      y1: (my).round(),
      x2: (mx + tickHalf).round(),
      y2: (my).round(),
      color: _peach,
      antialias: true,
      thickness: tickThickness,
    );
    img.drawLine(
      image,
      x1: (mx).round(),
      y1: (my - tickHalf).round(),
      x2: (mx).round(),
      y2: (my + tickHalf).round(),
      color: _peach,
      antialias: true,
      thickness: tickThickness,
    );
  }

  // Checkmark whose arms read as clock hands.
  final thickness = (0.10 * s).clamp(4, 20).round();
  final ax = cx - 0.20 * s;
  final ay = cy - 0.02 * s;
  final bx = cx - 0.04 * s;
  final by = cy + 0.14 * s;
  final cx2 = cx + 0.20 * s;
  final cy2 = cy - 0.14 * s;

  img.drawLine(
    image,
    x1: ax.round(),
    y1: ay.round(),
    x2: bx.round(),
    y2: by.round(),
    color: _ink,
    antialias: true,
    thickness: thickness,
  );
  img.drawLine(
    image,
    x1: bx.round(),
    y1: by.round(),
    x2: cx2.round(),
    y2: cy2.round(),
    color: _ink,
    antialias: true,
    thickness: thickness,
  );

  return image;
}

img.Image _drawSplashMark(int s) {
  final image = img.Image(width: s, height: s, numChannels: 4);
  // Transparent background; the cream splash background shows through.
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));

  final cx = s / 2;
  final cy = s / 2;
  final faceRadius = (0.40 * s).round();

  img.fillCircle(
    image,
    x: cx.round(),
    y: cy.round(),
    radius: faceRadius,
    color: _orange,
    antialias: true,
  );

  final thickness = (0.11 * s).clamp(8, 26).round();
  final ax = cx - 0.20 * s;
  final ay = cy - 0.02 * s;
  final bx = cx - 0.04 * s;
  final by = cy + 0.14 * s;
  final cx2 = cx + 0.20 * s;
  final cy2 = cy - 0.14 * s;

  img.drawLine(
    image,
    x1: ax.round(),
    y1: ay.round(),
    x2: bx.round(),
    y2: by.round(),
    color: _white,
    antialias: true,
    thickness: thickness,
  );
  img.drawLine(
    image,
    x1: bx.round(),
    y1: by.round(),
    x2: cx2.round(),
    y2: cy2.round(),
    color: _white,
    antialias: true,
    thickness: thickness,
  );

  return image;
}
