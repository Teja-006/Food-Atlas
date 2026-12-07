
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// On-device preferences: theme, text size, onboarding and profile cache.
class AppSettings extends ChangeNotifier {
  AppSettings._(this._prefs);

  static late AppSettings instance;

  static Future<void> init() async {
    instance = AppSettings._(
      await SharedPreferences.getInstance(),
    );
  }

  final SharedPreferences _prefs;

  static const _textScaleKey = 'text_scale';
  static const _onboardingKey = 'onboarding_seen';
  static const _themeKey = 'app_theme_mode';

  // --------------------------------------------------
  // TEXT SIZE
  // --------------------------------------------------

  double get textScale =>
      _prefs.getDouble(_textScaleKey) ?? 1.0;

  Future<void> setTextScale(double value) async {
    await _prefs.setDouble(_textScaleKey, value);
    notifyListeners();
  }

  // --------------------------------------------------
  // SYSTEM / LIGHT / DARK THEME
  // --------------------------------------------------

  /// Defaults to system appearance on new installations.
  String get themeMode =>
      _prefs.getString(_themeKey) ?? 'system';

  /// Converts the saved preference into Flutter's ThemeMode.
  ThemeMode get materialThemeMode {
    switch (themeMode) {
      case 'light':
        return ThemeMode.light;

      case 'dark':
        return ThemeMode.dark;

      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  /// True only when Dark Mode is manually selected.
  bool get isDarkMode => themeMode == 'dark';

  /// Whether the user is following device appearance.
  bool get isSystemTheme => themeMode == 'system';

  Future<void> setThemeMode(String value) async {
    if (!['system', 'light', 'dark'].contains(value)) {
      return;
    }

    await _prefs.setString(_themeKey, value);
    notifyListeners();
  }

  // --------------------------------------------------
  // ONBOARDING
  // --------------------------------------------------

  bool get onboardingSeen =>
      _prefs.getBool(_onboardingKey) ?? false;

  Future<void> markOnboardingSeen() =>
      _prefs.setBool(_onboardingKey, true);

  // --------------------------------------------------
  // GENERIC STRING STORAGE
  // --------------------------------------------------

  String? getString(String key) =>
      _prefs.getString(key);

  Future<void> setString(
    String key,
    String value,
  ) =>
      _prefs.setString(key, value);
}
