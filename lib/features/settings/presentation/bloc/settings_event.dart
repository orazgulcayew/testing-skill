part of 'settings_bloc.dart';

abstract class SettingsEvent {}

class LoadSettings extends SettingsEvent {}

class ThemeModeChanged extends SettingsEvent {
  final ThemeMode themeMode;

  ThemeModeChanged(this.themeMode);
}

class LanguageChanged extends SettingsEvent {
  final String languageCode;

  LanguageChanged(this.languageCode);
}

class SoundNotificationsToggled extends SettingsEvent {
  final bool enabled;

  SoundNotificationsToggled(this.enabled);
}

class PushNotificationsToggled extends SettingsEvent {
  final bool enabled;

  PushNotificationsToggled(this.enabled);
}

class VibrationToggled extends SettingsEvent {
  final bool enabled;

  VibrationToggled(this.enabled);
}

class DefaultExchangeChanged extends SettingsEvent {
  final String exchange;

  DefaultExchangeChanged(this.exchange);
}

class DefaultMarketCategoryChanged extends SettingsEvent {
  final String category;

  DefaultMarketCategoryChanged(this.category);
}
