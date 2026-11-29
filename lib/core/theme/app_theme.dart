import 'package:material_ui/material_ui.dart';

/// The look of the app, defined in one place.
/// Values come from the final design (28 Nov 2026).
abstract final class AppTheme {
  // Colours
  static const wine = Color(0xFF591D32);
  static const wineLight = Color(0xFF7A3450);
  static const wineDark = Color(0xFF45152A);
  static const teal = Color(0xFF2F7A76);
  static const sand = Color(0xFFD6B99A);
  static const sandDark = Color(0xFFB89A78);
  static const sandTint = Color(0xFFEADFD2);
  static const cream = Color(0xFFF7F1EA);
  static const charcoal = Color(0xFF2E2B2B);
  static const softText = Color(0xFF4A4545);
  static const line = Color(0xFFE4DCD2);
  static const error = Color(0xFFB3261E);

  /// Must match `family:` in pubspec.yaml.
  static const fontFamily = 'Tajawal';

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: wine).copyWith(
      primary: wine,
      onPrimary: Colors.white,
      secondary: teal,
      onSecondary: Colors.white,
      surface: cream,
      onSurface: charcoal,
      error: error,
      outline: line,
    );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: cream,
      fontFamily: fontFamily,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        backgroundColor: wine,
        foregroundColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: wine,
          foregroundColor: Colors.white,
          // Width 0 = only as wide as needed. Height 48 from the design.
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}