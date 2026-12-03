library settings;

import 'package:shared_preferences/shared_preferences.dart';

/// Keys for shared preferences
class SettingsKeys {
  static const a4Frequency = 'a4_frequency';
  static const themeMode = 'theme_mode';
  static const locale = 'locale';
  static const guitarTuning = 'guitar_tuning';
  static const selectedString = 'selected_string';
  static const autoDetectStrings = 'auto_detect_strings';
  static const fluteMode = 'flute_mode';
  static const showCents = 'show_cents';
  static const keepScreenOn = 'keep_screen_on';
}

/// App settings managed via SharedPreferences
class AppSettings {
  static const double _defaultA4 = 440.0;
  static const String _defaultTheme = 'system';
  static const String _defaultLocale = 'en';
  static const String _defaultTuning = 'standard';
  static const int _defaultString = 0; // 0 = auto
  static const bool _defaultAutoDetect = true;
  static const bool _defaultFluteMode = false;
  static const bool _defaultShowCents = true;
  static const bool _defaultKeepScreenOn = false;

  late SharedPreferences _prefs;

  /// Initialize settings
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// A4 calibration frequency (430-450 Hz)
  double get a4Frequency => _prefs.getDouble(SettingsKeys.a4Frequency) ?? _defaultA4;
  Future<void> setA4Frequency(double value) async {
    await _prefs.setDouble(SettingsKeys.a4Frequency, value.clamp(430.0, 450.0));
  }

  /// Theme mode: 'light', 'dark', 'system'
  String get themeMode => _prefs.getString(SettingsKeys.themeMode) ?? _defaultTheme;
  Future<void> setThemeMode(String value) async {
    await _prefs.setString(SettingsKeys.themeMode, value);
  }

  /// Locale: 'en', 'ne'
  String get locale => _prefs.getString(SettingsKeys.locale) ?? _defaultLocale;
  Future<void> setLocale(String value) async {
    await _prefs.setString(SettingsKeys.locale, value);
  }

  /// Guitar tuning preset ID
  String get guitarTuning => _prefs.getString(SettingsKeys.guitarTuning) ?? _defaultTuning;
  Future<void> setGuitarTuning(String value) async {
    await _prefs.setString(SettingsKeys.guitarTuning, value);
  }

  /// Selected string (0 = auto, 1-6 = manual)
  int get selectedString => _prefs.getInt(SettingsKeys.selectedString) ?? _defaultString;
  Future<void> setSelectedString(int value) async {
    await _prefs.setInt(SettingsKeys.selectedString, value.clamp(0, 6));
  }

  /// Auto-detect string enable
  bool get autoDetectStrings => _prefs.getBool(SettingsKeys.autoDetectStrings) ?? _defaultAutoDetect;
  Future<void> setAutoDetectStrings(bool value) async {
    await _prefs.setBool(SettingsKeys.autoDetectStrings, value);
  }

  /// Flute mode enable
  bool get fluteMode => _prefs.getBool(SettingsKeys.fluteMode) ?? _defaultFluteMode;
  Future<void> setFluteMode(bool value) async {
    await _prefs.setBool(SettingsKeys.fluteMode, value);
  }

  /// Show cents value
  bool get showCents => _prefs.getBool(SettingsKeys.showCents) ?? _defaultShowCents;
  Future<void> setShowCents(bool value) async {
    await _prefs.setBool(SettingsKeys.showCents, value);
  }

  /// Keep screen on
  bool get keepScreenOn => _prefs.getBool(SettingsKeys.keepScreenOn) ?? _defaultKeepScreenOn;
  Future<void> setKeepScreenOn(bool value) async {
    await _prefs.setBool(SettingsKeys.keepScreenOn, value);
  }

  /// Reset all settings to defaults
  Future<void> reset() async {
    await _prefs.clear();
  }
}