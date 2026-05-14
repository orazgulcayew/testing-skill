part of 'settings_bloc.dart';

class SettingsState {
  final SettingsModel settings;

  const SettingsState({
    required this.settings,
  });

  SettingsState copyWith({
    SettingsModel? settings,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
    );
  }
}
