part of 'alarm_bloc.dart';

abstract class AlarmEvent extends Equatable {
  const AlarmEvent();

  @override
  List<Object?> get props => [];
}

class LoadAlarms extends AlarmEvent {}

class LoadAlarmsByTicker extends AlarmEvent {
  final String tickerId;
  final bool activeOnly;

  const LoadAlarmsByTicker({
    required this.tickerId,
    this.activeOnly = true,
  });

  @override
  List<Object?> get props => [tickerId, activeOnly];
}

class DeleteAlarm extends AlarmEvent {
  final String id;

  const DeleteAlarm(this.id);

  @override
  List<Object?> get props => [id];
}

class ToggleAlarm extends AlarmEvent {
  final String id;
  final bool isActive;

  const ToggleAlarm(this.id, this.isActive);

  @override
  List<Object?> get props => [id];
}

class UpdateAlarmPrice extends AlarmEvent {
  final String id;
  final double price;

  const UpdateAlarmPrice({
    required this.id,
    required this.price,
  });

  @override
  List<Object?> get props => [id, price];
}

class CreateAlarm extends AlarmEvent {
  final String tickerId;
  final double price;
  final String triggerType;
  final String frequency;

  const CreateAlarm({
    required this.tickerId,
    required this.price,
    this.triggerType = 'crossing',
    this.frequency = 'once',
  });

  @override
  List<Object?> get props => [
        tickerId,
        price,
        triggerType,
        frequency,
      ];
}
