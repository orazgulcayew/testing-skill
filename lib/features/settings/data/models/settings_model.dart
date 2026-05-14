import 'package:flutter/material.dart';

/// Model class for app settings
class SettingsModel {
  /// Theme mode preference
  final ThemeMode themeMode;

  /// Selected language code (e.g., 'en', 'tr', 'ru')
  final String languageCode;

  /// Sound notifications enabled
  final bool soundNotificationsEnabled;

  /// Push notifications enabled
  final bool pushNotificationsEnabled;

  /// Vibration enabled
  final bool vibrationEnabled;

  /// Default exchange preference
  final String? defaultExchange;

  /// Default market category preference
  final String? defaultMarketCategory;

  /// Constructor with default values
  const SettingsModel({
    this.themeMode = ThemeMode.system,
    this.languageCode = 'en',
    this.soundNotificationsEnabled = true,
    this.pushNotificationsEnabled = false,
    this.vibrationEnabled = true,
    this.defaultExchange,
    this.defaultMarketCategory,
  });

  /// Create a model from a JSON map
  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    ThemeMode themeMode = ThemeMode.system;
    final themeModeString = json['themeMode'] as String?;
    if (themeModeString != null) {
      switch (themeModeString) {
        case 'light':
          themeMode = ThemeMode.light;
          break;
        case 'dark':
          themeMode = ThemeMode.dark;
          break;
        case 'system':
          themeMode = ThemeMode.system;
          break;
      }
    }

    return SettingsModel(
      themeMode: themeMode,
      languageCode: json['languageCode'] as String? ?? 'en',
      soundNotificationsEnabled:
          json['soundNotificationsEnabled'] as bool? ?? true,
      pushNotificationsEnabled:
          json['pushNotificationsEnabled'] as bool? ?? false,
      vibrationEnabled: json['vibrationEnabled'] as bool? ?? true,
      defaultExchange: json['defaultExchange'] as String?,
      defaultMarketCategory: json['defaultMarketCategory'] as String?,
    );
  }

  /// Convert the model to a JSON map
  Map<String, dynamic> toJson() => {
        'themeMode': themeMode == ThemeMode.light
            ? 'light'
            : themeMode == ThemeMode.dark
                ? 'dark'
                : 'system',
        'languageCode': languageCode,
        'soundNotificationsEnabled': soundNotificationsEnabled,
        'pushNotificationsEnabled': pushNotificationsEnabled,
        'vibrationEnabled': vibrationEnabled,
        'defaultExchange': defaultExchange,
        'defaultMarketCategory': defaultMarketCategory,
      };

  /// Create a copy of the model with updated values
  SettingsModel copyWith({
    ThemeMode? themeMode,
    String? languageCode,
    bool? soundNotificationsEnabled,
    bool? pushNotificationsEnabled,
    bool? vibrationEnabled,
    String? defaultExchange,
    String? defaultMarketCategory,
  }) {
    return SettingsModel(
      themeMode: themeMode ?? this.themeMode,
      languageCode: languageCode ?? this.languageCode,
      soundNotificationsEnabled:
          soundNotificationsEnabled ?? this.soundNotificationsEnabled,
      pushNotificationsEnabled:
          pushNotificationsEnabled ?? this.pushNotificationsEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      defaultExchange: defaultExchange ?? this.defaultExchange,
      defaultMarketCategory:
          defaultMarketCategory ?? this.defaultMarketCategory,
    );
  }
}
