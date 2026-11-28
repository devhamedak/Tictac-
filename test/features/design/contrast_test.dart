import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tictac/src/app/theme.dart';

/// WCAG 2.x relative luminance.
double _luminance(Color color) {
  double channel(double v) =>
      v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('palette contrast (WCAG AA: 4.5:1 for text)', () {
    const pairs = <String, (Color, Color)>{
      'ink on cream (body text)': (TictacColors.ink, TictacColors.cream),
      'ink on white (card text)': (TictacColors.ink, TictacColors.white),
      'inkSoft on cream (secondary text)': (
        TictacColors.inkSoft,
        TictacColors.cream,
      ),
      'ink on orange (primary action label)': (
        TictacColors.ink,
        TictacColors.orange,
      ),
      'ink on peach (highlight)': (TictacColors.ink, TictacColors.peach),
      'terracotta on cream (error text)': (
        TictacColors.terracotta,
        TictacColors.cream,
      ),
      'white on terracotta (on-error)': (
        TictacColors.white,
        TictacColors.terracotta,
      ),
    };

    for (final MapEntry(key: name, value: (fg, bg)) in pairs.entries) {
      test('$name meets 4.5:1', () {
        expect(
          _contrast(fg, bg),
          greaterThanOrEqualTo(4.5),
          reason: '$name contrast is ${_contrast(fg, bg).toStringAsFixed(2)}:1',
        );
      });
    }
  });
}
