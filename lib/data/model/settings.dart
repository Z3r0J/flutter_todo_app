import 'package:flutter/material.dart';

/// Model class representing user settings/preferences
class Settings {
  final ThemeMode themeMode;
  final String languageCode;

  Settings({required this.themeMode, required this.languageCode});

  /// Default settings
  factory Settings.defaultSettings() {
    return Settings(
      themeMode: ThemeMode.system,
      languageCode: 'es', // Spanish
    );
  }

  /// Copy with method for updating settings
  Settings copyWith({ThemeMode? themeMode, String? languageCode}) {
    return Settings(
      themeMode: themeMode ?? this.themeMode,
      languageCode: languageCode ?? this.languageCode,
    );
  }

  /// Get language name for display
  String getLanguageName() {
    switch (languageCode) {
      case 'en':
        return 'English';
      case 'es':
        return 'Español';
      case 'fr':
        return 'Français';
      default:
        return languageCode;
    }
  }

  /// Get theme name for display
  String getThemeName() {
    switch (themeMode) {
      case ThemeMode.light:
        return 'Claro';
      case ThemeMode.dark:
        return 'Oscuro';
      case ThemeMode.system:
        return 'Sistema';
    }
  }
}
