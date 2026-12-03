import 'package:shared_preferences/shared_preferences.dart';

/// The only class that touches SharedPreferences (small key-value
/// data saved on the phone). Keeping the keys here means no other file
/// can misspell one.
class PrefsService {
  PrefsService(this._prefs);

  final SharedPreferences _prefs;

  /// Loads the saved values from disk once, at app start.
  static Future<PrefsService> load() async =>
      PrefsService(await SharedPreferences.getInstance());

  static const _themeKey = 'theme_mode'; // 'system' | 'light' | 'dark'
  static const _langKey = 'language'; // 'en' | 'ar', null = phone default

  String? get themeMode => _prefs.getString(_themeKey);
  Future<void> setThemeMode(String value) => _prefs.setString(_themeKey, value);

  String? get language => _prefs.getString(_langKey);
  Future<void> setLanguage(String value) => _prefs.setString(_langKey, value);
}
