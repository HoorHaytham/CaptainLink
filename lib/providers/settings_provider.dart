import 'package:flutter/material.dart';

import '../services/prefs_service.dart';

/// Holds the user's theme and language choice.
///
/// It is a ChangeNotifier: when a value changes it calls
/// notifyListeners(), and every widget that watches it rebuilds
/// (here: MaterialApp, so the whole app switches theme/language).
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs)
    : _themeMode = _parseTheme(_prefs.themeMode),
      _locale = _prefs.language == null ? null : Locale(_prefs.language!);

  final PrefsService _prefs;

  ThemeMode _themeMode;
  Locale? _locale; // null = follow the phone's language

  ThemeMode get themeMode => _themeMode;
  Locale? get locale => _locale;

  void setThemeMode(ThemeMode mode) {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners(); // update the UI now...
    _prefs.setThemeMode(mode.name); // ...and save for next launch
  }

  void setLocale(Locale locale) {
    if (locale == _locale) return;
    _locale = locale;
    notifyListeners();
    _prefs.setLanguage(locale.languageCode);
  }

  /// First-run help (per account). Read once when a home screen opens.
  bool introSeen(String uid) => _prefs.introSeen(uid);
  void markIntroSeen(String uid) => _prefs.setIntroSeen(uid);

  /// The guided tour ran once (finished or skipped): Profile stops
  /// offering it.
  bool tourSeen(String uid) => _prefs.tourSeen(uid);
  void markTourSeen(String uid) {
    _prefs.setTourSeen(uid);
    notifyListeners(); // "Take the tour" disappears now
  }

  bool startHidden(String uid) => _prefs.startHidden(uid);
  void hideStart(String uid) {
    _prefs.setStartHidden(uid);
    notifyListeners(); // the card disappears now
  }

  static ThemeMode _parseTheme(String? value) => ThemeMode.values.firstWhere(
    (m) => m.name == value,
    orElse: () => ThemeMode.system,
  );
}
