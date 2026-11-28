import 'package:material_ui/material_ui.dart';

/// Tictac's visual identity: the supplied cream/peach/orange/white palette,
/// warm-neutral text, and a muted terracotta reserved for errors, Urgent,
/// and destructive actions.
abstract final class TictacColors {
  static const Color orange = Color(0xFFFF8A3D); // primary actions
  static const Color peach = Color(0xFFFFB47F); // highlights
  static const Color sand = Color(0xFFF3DCCB); // dividers, secondary surfaces
  static const Color cream = Color(0xFFFFF0DF); // dominant background
  static const Color white = Color(0xFFFFFFFF); // cards
  static const Color ink = Color(0xFF3E2C22); // warm-neutral foreground
  static const Color inkSoft = Color(0xFF6B584B); // secondary foreground
  static const Color terracotta = Color(0xFFB23A17); // errors / destructive
  static const Color orangeDeep = Color(0xFFC85A10); // High Priority cue
}

ThemeData buildTictacTheme() {
  const colorScheme = ColorScheme.light(
    primary: TictacColors.orange,
    onPrimary: TictacColors.ink,
    primaryContainer: TictacColors.peach,
    onPrimaryContainer: TictacColors.ink,
    secondary: TictacColors.peach,
    onSecondary: TictacColors.ink,
    surface: TictacColors.cream,
    onSurface: TictacColors.ink,
    surfaceContainerLowest: TictacColors.white,
    onSurfaceVariant: TictacColors.inkSoft,
    outline: TictacColors.sand,
    error: TictacColors.terracotta,
    onError: TictacColors.white,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    fontFamily: 'Nunito Sans',
    scaffoldBackgroundColor: TictacColors.cream,
    appBarTheme: const AppBarTheme(
      backgroundColor: TictacColors.cream,
      foregroundColor: TictacColors.ink,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Nunito Sans',
        color: TictacColors.ink,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      color: TictacColors.white,
      elevation: 1.5,
      shadowColor: TictacColors.ink.withValues(alpha: 0.15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: EdgeInsets.zero,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: TictacColors.white,
      indicatorColor: TictacColors.peach.withValues(alpha: 0.45),
      iconTheme: const WidgetStatePropertyAll(
        IconThemeData(color: TictacColors.ink),
      ),
      labelTextStyle: const WidgetStatePropertyAll(
        TextStyle(
          fontFamily: 'Nunito Sans',
          fontWeight: FontWeight.w600,
          color: TictacColors.ink,
        ),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: TictacColors.orange,
      foregroundColor: TictacColors.ink,
      shape: StadiumBorder(),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: TictacColors.orange,
        foregroundColor: TictacColors.ink,
        minimumSize: const Size(64, 48),
        textStyle: const TextStyle(
          fontFamily: 'Nunito Sans',
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: TictacColors.sand,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: TictacColors.ink,
      contentTextStyle: TextStyle(
        fontFamily: 'Nunito Sans',
        color: TictacColors.white,
      ),
    ),
  );
}
