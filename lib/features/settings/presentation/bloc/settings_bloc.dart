import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/settings_model.dart';

part 'settings_event.dart';
part 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SharedPreferences _prefs;
  static const String settingsKey = 'app_settings';
  static const String _oldThemeModeKey = 'theme_mode'; // For migration

  SettingsBloc({required SharedPreferences prefs})
      : _prefs = prefs,
        super(_loadInitialSettings(prefs)) {
    on<LoadSettings>(_onLoadSettings);
    on<ThemeModeChanged>(_onThemeModeChanged);
    on<LanguageChanged>(_onLanguageChanged);
    on<SoundNotificationsToggled>(_onSoundNotificationsToggled);
    on<PushNotificationsToggled>(_onPushNotificationsToggled);
    on<VibrationToggled>(_onVibrationToggled);
    on<DefaultExchangeChanged>(_onDefaultExchangeChanged);
    on<DefaultMarketCategoryChanged>(_onDefaultMarketCategoryChanged);
  }

  static SettingsState _loadInitialSettings(SharedPreferences prefs) {
    final jsonString = prefs.getString(settingsKey);

    // Migrate from old theme_mode key if settings don't exist
    if (jsonString == null) {
      final oldThemeMode = prefs.getString(_oldThemeModeKey);
      if (oldThemeMode != null) {
        // Migrate old theme preference
        ThemeMode themeMode = ThemeMode.system;
        switch (oldThemeMode) {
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

        final migratedSettings = SettingsModel(themeMode: themeMode);
        // Save migrated settings
        final migratedJson = jsonEncode(migratedSettings.toJson());
        prefs.setString(settingsKey, migratedJson);
        // Remove old key
        prefs.remove(_oldThemeModeKey);

        return SettingsState(settings: migratedSettings);
      }

      return const SettingsState(settings: SettingsModel());
    }

    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      final settings = SettingsModel.fromJson(json);
      return SettingsState(settings: settings);
    } catch (e) {
      // If parsing fails, return default settings
      return const SettingsState(settings: SettingsModel());
    }
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    final jsonString = _prefs.getString(settingsKey);
    if (jsonString == null) {
      emit(const SettingsState(settings: SettingsModel()));
      return;
    }

    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      final settings = SettingsModel.fromJson(json);
      emit(SettingsState(settings: settings));
    } catch (e) {
      emit(const SettingsState(settings: SettingsModel()));
    }
  }

  Future<void> _onThemeModeChanged(
    ThemeModeChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updatedSettings = state.settings.copyWith(themeMode: event.themeMode);
    await _saveSettings(updatedSettings);
    emit(SettingsState(settings: updatedSettings));
  }

  Future<void> _onLanguageChanged(
    LanguageChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updatedSettings =
        state.settings.copyWith(languageCode: event.languageCode);
    await _saveSettings(updatedSettings);
    emit(SettingsState(settings: updatedSettings));
  }

  Future<void> _onSoundNotificationsToggled(
    SoundNotificationsToggled event,
    Emitter<SettingsState> emit,
  ) async {
    final updatedSettings =
        state.settings.copyWith(soundNotificationsEnabled: event.enabled);
    await _saveSettings(updatedSettings);
    emit(SettingsState(settings: updatedSettings));
  }

  Future<void> _onPushNotificationsToggled(
    PushNotificationsToggled event,
    Emitter<SettingsState> emit,
  ) async {
    final updatedSettings =
        state.settings.copyWith(pushNotificationsEnabled: event.enabled);
    await _saveSettings(updatedSettings);
    emit(SettingsState(settings: updatedSettings));
  }

  Future<void> _onVibrationToggled(
    VibrationToggled event,
    Emitter<SettingsState> emit,
  ) async {
    final updatedSettings =
        state.settings.copyWith(vibrationEnabled: event.enabled);
    await _saveSettings(updatedSettings);
    emit(SettingsState(settings: updatedSettings));
  }

  Future<void> _onDefaultExchangeChanged(
    DefaultExchangeChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updatedSettings =
        state.settings.copyWith(defaultExchange: event.exchange);
    await _saveSettings(updatedSettings);
    emit(SettingsState(settings: updatedSettings));
  }

  Future<void> _onDefaultMarketCategoryChanged(
    DefaultMarketCategoryChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final updatedSettings =
        state.settings.copyWith(defaultMarketCategory: event.category);
    await _saveSettings(updatedSettings);
    emit(SettingsState(settings: updatedSettings));
  }

  Future<void> _saveSettings(SettingsModel settings) async {
    final jsonString = jsonEncode(settings.toJson());
    await _prefs.setString(settingsKey, jsonString);
  }
}
