import 'package:coinalarm/features/chart/drawing/models/magnet_mode.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/preferences_model.dart';
import '../../../data/repositories/preferences_repository.dart';

part 'preferences_event.dart';
part 'preferences_state.dart';

class PreferencesBloc extends Bloc<PreferencesEvent, PreferencesState> {
  final PreferencesRepository _repository;

  PreferencesBloc({
    required PreferencesRepository repository,
  })  : _repository = repository,
        super(PreferencesState.initial()) {
    on<LoadPreferences>(_onLoadPreferences);
    on<UpdateLastInterval>(_onUpdateLastInterval);
    on<AddFavoriteInterval>(_onAddFavoriteInterval);
    on<RemoveFavoriteInterval>(_onRemoveFavoriteInterval);
    on<UpdateDrawerSettings>(_onUpdateDrawerSettings);
    on<SetLastSelectedDrawingTool>(_onSetLastSelectedDrawingTool);
    on<SetMagnetMode>(_onSetMagnetMode);
    on<SetDrawingModeLocked>(_onSetDrawingModeLocked);
    on<AddFavoriteDrawingTool>(_onAddFavoriteDrawingTool);
    on<RemoveFavoriteDrawingTool>(_onRemoveFavoriteDrawingTool);
    on<ReorderFavoriteDrawingTools>(_onReorderFavoriteDrawingTools);
    on<SetFavoritePanelVisible>(_onSetFavoritePanelVisible);
    on<AddFavoriteIndicator>(_onAddFavoriteIndicator);
    on<RemoveFavoriteIndicator>(_onRemoveFavoriteIndicator);
    on<SetIndicatorPanelOverlayExpanded>(_onSetIndicatorPanelOverlayExpanded);
    on<SetLastVisitedTickerId>(_onSetLastVisitedTickerId);
  }

  Future<void> _onLoadPreferences(
    LoadPreferences event,
    Emitter<PreferencesState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      final preferences = _repository.getPreferences();
      emit(state.copyWith(
        preferences: preferences,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: e.toString(),
      ));
    }
  }

  Future<void> _onUpdateLastInterval(
    UpdateLastInterval event,
    Emitter<PreferencesState> emit,
  ) async {
    try {
      await _repository.setLastInterval(event.interval);
      final preferences = _repository.getPreferences();
      emit(state.copyWith(preferences: preferences));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onAddFavoriteInterval(
    AddFavoriteInterval event,
    Emitter<PreferencesState> emit,
  ) async {
    try {
      await _repository.addFavoriteInterval(event.interval);
      final preferences = _repository.getPreferences();
      emit(state.copyWith(preferences: preferences));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onRemoveFavoriteInterval(
    RemoveFavoriteInterval event,
    Emitter<PreferencesState> emit,
  ) async {
    try {
      await _repository.removeFavoriteInterval(event.interval);
      final preferences = _repository.getPreferences();
      emit(state.copyWith(preferences: preferences));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onUpdateDrawerSettings(
    UpdateDrawerSettings event,
    Emitter<PreferencesState> emit,
  ) async {
    try {
      await _repository.setDrawerSettings(
        width: event.width,
        isOpen: event.isOpen,
        lastSelectedFeature: event.lastSelectedFeature,
      );
      final preferences = _repository.getPreferences();
      emit(state.copyWith(preferences: preferences));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onSetLastSelectedDrawingTool(
    SetLastSelectedDrawingTool event,
    Emitter<PreferencesState> emit,
  ) async {
    try {
      await _repository.setLastSelectedDrawingTool(
        group: event.group,
        tool: event.tool,
      );
      final preferences = _repository.getPreferences();
      emit(state.copyWith(preferences: preferences));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onSetMagnetMode(
    SetMagnetMode event,
    Emitter<PreferencesState> emit,
  ) async {
    try {
      await _repository.setMagnetMode(event.magnetMode);
      final preferences = _repository.getPreferences();
      emit(state.copyWith(preferences: preferences));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onSetDrawingModeLocked(
    SetDrawingModeLocked event,
    Emitter<PreferencesState> emit,
  ) async {
    try {
      await _repository.setDrawingModeLocked(event.locked);
      final preferences = _repository.getPreferences();
      emit(state.copyWith(preferences: preferences));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onAddFavoriteDrawingTool(
    AddFavoriteDrawingTool event,
    Emitter<PreferencesState> emit,
  ) async {
    try {
      await _repository.addFavoriteDrawingTool(event.toolId);
      final preferences = _repository.getPreferences();
      emit(state.copyWith(preferences: preferences));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onRemoveFavoriteDrawingTool(
    RemoveFavoriteDrawingTool event,
    Emitter<PreferencesState> emit,
  ) async {
    try {
      await _repository.removeFavoriteDrawingTool(event.toolId);
      final preferences = _repository.getPreferences();
      emit(state.copyWith(preferences: preferences));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onReorderFavoriteDrawingTools(
    ReorderFavoriteDrawingTools event,
    Emitter<PreferencesState> emit,
  ) async {
    try {
      await _repository.reorderFavoriteDrawingTools(event.orderedIds);
      final preferences = _repository.getPreferences();
      emit(state.copyWith(preferences: preferences));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onSetFavoritePanelVisible(
    SetFavoritePanelVisible event,
    Emitter<PreferencesState> emit,
  ) async {
    try {
      await _repository.setFavoritePanelVisible(event.visible);
      final preferences = _repository.getPreferences();
      emit(state.copyWith(preferences: preferences));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onAddFavoriteIndicator(
    AddFavoriteIndicator event,
    Emitter<PreferencesState> emit,
  ) async {
    try {
      await _repository.addFavoriteIndicator(event.indicatorId);
      final preferences = _repository.getPreferences();
      emit(state.copyWith(preferences: preferences));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onRemoveFavoriteIndicator(
    RemoveFavoriteIndicator event,
    Emitter<PreferencesState> emit,
  ) async {
    try {
      await _repository.removeFavoriteIndicator(event.indicatorId);
      final preferences = _repository.getPreferences();
      emit(state.copyWith(preferences: preferences));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onSetIndicatorPanelOverlayExpanded(
    SetIndicatorPanelOverlayExpanded event,
    Emitter<PreferencesState> emit,
  ) async {
    try {
      await _repository.setIndicatorPanelOverlayExpanded(event.expanded);
      final preferences = _repository.getPreferences();
      emit(state.copyWith(preferences: preferences));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> _onSetLastVisitedTickerId(
    SetLastVisitedTickerId event,
    Emitter<PreferencesState> emit,
  ) async {
    try {
      await _repository.setLastVisitedTickerId(event.tickerId);
      final preferences = _repository.getPreferences();
      emit(state.copyWith(preferences: preferences));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }
}
