import 'package:material_ui/material_ui.dart';

/// Tictac's identity colors, mirrored from lib/src/app/theme.dart so this
//  tool has no dependency on the app.
const Color tictacOrange = Color(0xFFFF8A3D);
const Color tictacCream = Color(0xFFFFF0DF);

/// Tictac's original mark: a bold checkmark inside a clock ring, tying
/// together Tasks and time.
void paintTictacMark(Canvas canvas, Size size, {Color color = tictacCream}) {
  final s = size.width;
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = s * 0.10
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  // Clock ring.
  canvas.drawCircle(Offset(s / 2, s / 2), s * 0.30, paint);

  // Checkmark; its long arm reaches toward 2 o'clock like a clock hand.
  final check = Path()
    ..moveTo(s * 0.365, s * 0.51)
    ..lineTo(s * 0.465, s * 0.615)
    ..lineTo(s * 0.655, s * 0.375);
  canvas.drawPath(check, paint);
}

/// The legacy launcher icon: full-bleed orange square with the cream mark.
void paintLauncherIcon(Canvas canvas, Size size) {
  canvas.drawRect(Offset.zero & size, Paint()..color = tictacOrange);
  final markSize = size.width * 0.72;
  final offset = (size.width - markSize) / 2;
  canvas.save();
  canvas.translate(offset, offset);
  paintTictacMark(canvas, Size.square(markSize));
  canvas.restore();
}

/// The adaptive-icon foreground and splash mark: transparent background,
/// mark sized to stay inside the 66 dp safe zone of a 108 dp canvas.
void paintAdaptiveForeground(Canvas canvas, Size size) {
  final markSize = size.width * 0.60;
  final offset = (size.width - markSize) / 2;
  canvas.save();
  canvas.translate(offset, offset);
  paintTictacMark(canvas, Size.square(markSize));
  canvas.restore();
}
