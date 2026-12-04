import 'package:material_ui/material_ui.dart';

class ForensicColors {
  static const Color backdrop = Color(0xFFF3ECE0);
  static const Color canvas = Color(0xFFFBF6EB);
  static const Color canvasGradientEnd = Color(0xFFF4ECDC);
  static const Color surface = Color(0xFFF7F1E5);
  static const Color surfaceElevated = Color(0xFFEDE4D3);
  static const Color border = Color(0xFFDCD0BA);
  static const Color borderStrong = Color(0xFFC5B395);

  static const Color textPrimary = Color(0xFF241E19);
  static const Color textSecondary = Color(0xFF574C41);
  static const Color textMuted = Color(0xFF857767);

  static const Color accent = Color(0xFF8E6D3F);
  static const Color accentOnFill = Color(0xFFFBF6EB);
  static const Color accentSurface = Color(0xFFEDE2CE);
  static const Color accentBorder = Color(0xFFC2A87E);

  static const Color authentic = Color(0xFF2E6F52);
  static const Color authenticSurface = Color(0xFFE5EFE9);
  static const Color authenticBorder = Color(0xFFA7C7B7);

  static const Color deepfake = Color(0xFF9E3333);
  static const Color deepfakeSurface = Color(0xFFF5E5E5);
  static const Color deepfakeBorder = Color(0xFFD4A3A3);

  static const Color warning = Color(0xFFA67228);
}

ThemeData buildForensicTheme() {
  return ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    scaffoldBackgroundColor: ForensicColors.backdrop,
    colorScheme: const ColorScheme.light(
      primary: ForensicColors.accent,
      onPrimary: ForensicColors.accentOnFill,
      surface: ForensicColors.surface,
      onSurface: ForensicColors.textPrimary,
      error: ForensicColors.deepfake,
    ),
    dividerColor: ForensicColors.border,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ForensicColors.textPrimary,
        foregroundColor: ForensicColors.canvas,
        disabledBackgroundColor: ForensicColors.surfaceElevated,
        disabledForegroundColor: ForensicColors.textMuted,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ForensicColors.textSecondary,
        backgroundColor: ForensicColors.canvas,
        side: const BorderSide(color: ForensicColors.borderStrong),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
    ),
  );
}
