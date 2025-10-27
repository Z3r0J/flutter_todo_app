import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_todo_app/data/model/settings.dart';
import 'package:flutter_todo_app/data/services/preferences_service.dart';

/// Controller for managing application settings
class SettingsController extends ChangeNotifier {
  final PreferencesService _preferencesService;

  Settings _settings = Settings.defaultSettings();
  bool _isLoading = false;

  Settings get settings => _settings;
  ThemeMode get themeMode => _settings.themeMode;
  String get languageCode => _settings.languageCode;
  bool get isLoading => _isLoading;

  SettingsController(this._preferencesService);

  /// Load settings from SharedPreferences
  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();

    try {
      final themeMode = await _preferencesService.getThemeMode();
      final languageCode = await _preferencesService.getLanguageCode();

      _settings = Settings(themeMode: themeMode, languageCode: languageCode);

      if (kDebugMode) {
        print(
          'Settings loaded: Theme=${_settings.getThemeName()}, Language=${_settings.getLanguageName()}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading settings: $e');
      }
      _settings = Settings.defaultSettings();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update theme mode
  Future<void> setThemeMode(ThemeMode themeMode) async {
    try {
      await _preferencesService.setThemeMode(themeMode);
      _settings = _settings.copyWith(themeMode: themeMode);
      notifyListeners();

      if (kDebugMode) {
        print('Theme mode updated to: ${_settings.getThemeName()}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating theme mode: $e');
      }
    }
  }

  /// Update language code
  Future<void> setLanguageCode(String languageCode) async {
    try {
      await _preferencesService.setLanguageCode(languageCode);
      _settings = _settings.copyWith(languageCode: languageCode);
      notifyListeners();

      if (kDebugMode) {
        print('Language updated to: ${_settings.getLanguageName()}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating language: $e');
      }
    }
  }

  /// Save current settings (both theme and language)
  Future<void> saveSettings() async {
    try {
      await _preferencesService.setThemeMode(_settings.themeMode);
      await _preferencesService.setLanguageCode(_settings.languageCode);

      if (kDebugMode) {
        print('Settings saved successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error saving settings: $e');
      }
    }
  }

  /// Reset settings to default
  Future<void> resetSettings() async {
    try {
      await _preferencesService.clearPreferences();
      _settings = Settings.defaultSettings();
      notifyListeners();

      if (kDebugMode) {
        print('Settings reset to default');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error resetting settings: $e');
      }
    }
  }
}
