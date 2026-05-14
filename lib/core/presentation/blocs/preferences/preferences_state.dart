part of 'preferences_bloc.dart';

class PreferencesState {
  final PreferencesModel preferences;
  final bool isLoading;
  final String? error;

  const PreferencesState({
    required this.preferences,
    this.isLoading = false,
    this.error,
  });

  factory PreferencesState.initial() {
    return PreferencesState(
      preferences: PreferencesModel(),
      isLoading: true,
    );
  }

  PreferencesState copyWith({
    PreferencesModel? preferences,
    bool? isLoading,
    String? error,
  }) {
    return PreferencesState(
      preferences: preferences ?? this.preferences,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}
