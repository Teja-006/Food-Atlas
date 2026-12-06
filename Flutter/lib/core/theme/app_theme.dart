import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colour tokens taken from the Food Atlas references.
class FoodColors {
  static const ivory = Color(0xFFFBF7F0);
  static const cream = Color(0xFFFFFCF7);
  static const sand = Color(0xFFF3E9DA);
  static const beige = Color(0xFFE8D9C4);
  static const espresso = Color(0xFF3B2416);
  static const brown = Color(0xFF7A4A22);
  static const brownLight = Color(0xFF9A6234);
  static const caramel = Color(0xFFC9893A);
  static const mute = Color(0xFF8C7B6B);
  static const line = Color(0xFFE9DCCB);
  static const danger = Color(0xFFB8362B);
  static const success = Color(0xFF2F7D57);

  // Dark theme colours.
  static const darkBackground = Color(0xFF121212);
  static const darkSurface = Color(0xFF1B1B1B);
  static const darkCard = Color(0xFF1E1E1E);
  static const darkLine = Color(0xFF383838);
  static const darkText = Color(0xFFF5F3EF);
  static const darkMuted = Color(0xFFA7A7A7);
  static const darkSoftSurface = Color(0xFF2A2A2A);
  static const darkAccent = Color(0xFFD97757);
}

/// Opacity helper that works on every Flutter version.
extension FoodColorX on Color {
  Color o(double opacity) => withAlpha(
        ((opacity * 255).round().clamp(0, 255) as num).toInt(),
      );
}

class FoodShadows {
  static const soft = [
    BoxShadow(
      color: Color(0x143B2416),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  static const lifted = [
    BoxShadow(
      color: Color(0x2E3B2416),
      blurRadius: 32,
      offset: Offset(0, 16),
    ),
  ];
}

/// Display font (Fraunces) for headings and the logo.
TextStyle displayFont({
  double size = 28,
  FontWeight weight = FontWeight.w600,
  Color? color,
}) {
  return GoogleFonts.fraunces(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: 1.15,
  );
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: FoodColors.brown,
    primary: FoodColors.brown,
    brightness: Brightness.light,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: scheme,
    scaffoldBackgroundColor: FoodColors.ivory,
  );

  return base.copyWith(
    textTheme: GoogleFonts.manropeTextTheme(base.textTheme).apply(
      bodyColor: FoodColors.espresso,
      displayColor: FoodColors.espresso,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: FoodColors.ivory,
      foregroundColor: FoodColors.espresso,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: const CardThemeData(
      color: FoodColors.cream,
      surfaceTintColor: Colors.transparent,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: FoodColors.brown,
        foregroundColor: Colors.white,
        disabledBackgroundColor: FoodColors.brownLight,
        minimumSize: const Size.fromHeight(54),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: FoodColors.espresso,
        backgroundColor: Colors.white,
        side: const BorderSide(color: FoodColors.line),
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: FoodColors.espresso,
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: FoodColors.line,
      space: 1,
      thickness: 1,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: FoodColors.cream,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: FoodColors.cream,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  );
}

ThemeData buildDarkAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: FoodColors.darkAccent,
    brightness: Brightness.dark,
    primary: FoodColors.darkAccent,
    surface: FoodColors.darkSurface,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: FoodColors.darkBackground,
  );

  return base.copyWith(
    textTheme: GoogleFonts.manropeTextTheme(base.textTheme).apply(
      bodyColor: FoodColors.darkText,
      displayColor: FoodColors.darkText,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: FoodColors.darkBackground,
      foregroundColor: FoodColors.darkText,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: FoodColors.darkCard,
      hintStyle: const TextStyle(color: FoodColors.darkMuted),
      labelStyle: const TextStyle(color: FoodColors.darkMuted),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: FoodColors.darkLine),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: FoodColors.caramel, width: 1.5),
      ),
    ),
    cardTheme: const CardThemeData(
      color: FoodColors.darkCard,
      surfaceTintColor: Colors.transparent,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: FoodColors.darkAccent,
        foregroundColor: Colors.white,
        disabledBackgroundColor: FoodColors.darkAccent,
        minimumSize: const Size.fromHeight(54),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: FoodColors.darkText,
        backgroundColor: FoodColors.darkSurface,
        side: const BorderSide(color: FoodColors.darkLine),
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: FoodColors.darkCard,
      contentTextStyle: const TextStyle(
        color: FoodColors.darkText,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: FoodColors.darkLine,
      space: 1,
      thickness: 1,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: FoodColors.darkSurface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: FoodColors.darkSurface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  );
}

/// Semantic, brightness-aware colours for screen-level UI.
/// Use these instead of fixed light-palette values inside widgets.
extension FoodThemeColors on BuildContext {
  bool get foodIsDark => Theme.of(this).brightness == Brightness.dark;
  Color get foodBackground => foodIsDark ? FoodColors.darkBackground : FoodColors.ivory;
  Color get foodCard => foodIsDark ? FoodColors.darkCard : FoodColors.cream;
  Color get foodSurface => foodIsDark ? FoodColors.darkSurface : FoodColors.cream;
  Color get foodSoftSurface => foodIsDark ? FoodColors.darkSoftSurface : FoodColors.sand;
  Color get foodText => foodIsDark ? FoodColors.darkText : FoodColors.espresso;
  Color get foodMuted => foodIsDark ? FoodColors.darkMuted : FoodColors.mute;
  Color get foodBorder => foodIsDark ? FoodColors.darkLine : FoodColors.line;
  Color get foodPrimary => foodIsDark ? FoodColors.darkAccent : FoodColors.brown;
  Color get foodPrimaryLight => foodIsDark ? const Color(0xFFE49378) : FoodColors.brownLight;
  Color get foodAccent => foodIsDark ? FoodColors.darkAccent : FoodColors.caramel;
  Color get foodDanger => foodIsDark ? const Color(0xFFFF8A80) : FoodColors.danger;
  Color get foodSuccess => foodIsDark ? const Color(0xFF81C995) : FoodColors.success;
}
