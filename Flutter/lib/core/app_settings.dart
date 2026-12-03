import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small on-device preferences: text size, "onboarding seen", and a cache of
/// the profile. Call [AppSettings.init] once before `runApp`.
class AppSettings extends ChangeNotifier {
  AppSettings._(this._prefs);

  static late AppSettings instance;

  static Future<void> init() async {
    instance = AppSettings._(await SharedPreferences.getInstance());
  }

  final SharedPreferences _prefs;

  static const _textScaleKey = 'text_scale';
  static const _onboardingKey = 'onboarding_seen';

  double get textScale => _prefs.getDouble(_textScaleKey) ?? 1.0;

  Future<void> setTextScale(double value) async {
    await _prefs.setDouble(_textScaleKey, value);
    notifyListeners();
  }

  bool get onboardingSeen => _prefs.getBool(_onboardingKey) ?? false;

  Future<void> markOnboardingSeen() => _prefs.setBool(_onboardingKey, true);

  String? getString(String key) => _prefs.getString(key);

  Future<void> setString(String key, String value) => _prefs.setString(key, value);
}
