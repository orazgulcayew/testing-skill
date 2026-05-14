import 'package:coinalarm/features/alarm/data/repositories/alarm_repository_impl.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/alarm.dart';

part 'alarm_event.dart';
part 'alarm_state.dart';

class AlarmBloc extends Bloc<AlarmEvent, AlarmState> {
  final AlarmRepository _repository;

  AlarmBloc({required AlarmRepository repository})
      : _repository = repository,
        super(const AlarmState()) {
    on<LoadAlarms>(_onLoadAlarms);
    on<LoadAlarmsByTicker>(_onLoadAlarmsByTicker);
    on<DeleteAlarm>(_onDeleteAlarm);
    on<ToggleAlarm>(_onToggleAlarm);
    on<UpdateAlarmPrice>(_onUpdateAlarmPrice);
    on<CreateAlarm>(_onCreateAlarm);
  }

  Future<void> _onLoadAlarms(LoadAlarms event, Emitter<AlarmState> emit) async {
    emit(state.copyWith(isLoading: true, filterByTicker: null));
    try {
      final alarms = await _repository.getAlarms();
      if (alarms.success) {
        emit(state.copyWith(
          alarms: alarms.data ?? [],
          isLoading: false,
        ));
      } else {
        emit(state.copyWith(
          isLoading: false,
          error: alarms.message,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: e.toString(),
      ));
    }
  }

  Future<void> _onLoadAlarmsByTicker(
      LoadAlarmsByTicker event, Emitter<AlarmState> emit) async {
    emit(state.copyWith(filterByTicker: event.tickerId));
  }

  Future<void> _onDeleteAlarm(
      DeleteAlarm event, Emitter<AlarmState> emit) async {
    try {
      await _repository.deleteAlarm(event.id);
      emit(state.copyWith(
        alarms: state.alarms.where((alarm) => alarm.id != event.id).toList(),
      ));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onToggleAlarm(
      ToggleAlarm event, Emitter<AlarmState> emit) async {
    try {
      await _repository.toggleAlarm(event.id, event.isActive);
      emit(state.copyWith(
        alarms: state.alarms.map((alarm) {
          if (alarm.id == event.id) {
            return Alarm(
              id: alarm.id,
              tickerId: alarm.tickerId,
              ticker: alarm.ticker,
              price: alarm.price,
              triggerType: alarm.triggerType,
              frequency: alarm.frequency,
              isActive: !alarm.isActive,
              createdAt: alarm.createdAt,
              updatedAt: DateTime.now(),
              lastTriggeredAt: alarm.lastTriggeredAt,
            );
          }
          return alarm;
        }).toList(),
      ));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onUpdateAlarmPrice(
      UpdateAlarmPrice event, Emitter<AlarmState> emit) async {
    try {
      await _repository.updateAlarmPrice(event.id, event.price);
      emit(state.copyWith(
        alarms: state.alarms.map((alarm) {
          if (alarm.id == event.id) {
            return Alarm(
              id: alarm.id,
              tickerId: alarm.tickerId,
              ticker: alarm.ticker,
              price: event.price,
              triggerType: alarm.triggerType,
              frequency: alarm.frequency,
              isActive: alarm.isActive,
              createdAt: alarm.createdAt,
              updatedAt: DateTime.now(),
              lastTriggeredAt: alarm.lastTriggeredAt,
            );
          }
          return alarm;
        }).toList(),
      ));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onCreateAlarm(
    CreateAlarm event,
    Emitter<AlarmState> emit,
  ) async {
    try {
      final alarm = await _repository.createAlarm(
        tickerId: event.tickerId,
        price: event.price,
        triggerType: event.triggerType,
        frequency: event.frequency,
      );

      if (alarm.success && alarm.data != null) {
        emit(state.copyWith(
          alarms: [alarm.data!, ...state.alarms],
        ));
      } else {
        emit(state.copyWith(error: alarm.message));
      }
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }
}
