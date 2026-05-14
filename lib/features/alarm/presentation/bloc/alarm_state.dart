part of 'alarm_bloc.dart';

class AlarmState extends Equatable {
  final List<Alarm> alarms;
  final bool isLoading;
  final String? error;
  final String? filterByTicker;

  const AlarmState({
    this.alarms = const [],
    this.isLoading = false,
    this.error,
    this.filterByTicker,
  });

  AlarmState copyWith({
    List<Alarm>? alarms,
    bool? isLoading,
    String? error,
    String? filterByTicker,
  }) {
    return AlarmState(
      alarms: alarms ?? this.alarms,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      filterByTicker: filterByTicker ?? this.filterByTicker,
    );
  }

  @override
  List<Object?> get props => [alarms, isLoading, error, filterByTicker];
}
