part of 'preferences_bloc.dart';

abstract class PreferencesEvent {}

class LoadPreferences extends PreferencesEvent {}

class UpdateLastInterval extends PreferencesEvent {
  final String interval;

  UpdateLastInterval(this.interval);
}

class AddFavoriteInterval extends PreferencesEvent {
  final String interval;

  AddFavoriteInterval(this.interval);
}

class RemoveFavoriteInterval extends PreferencesEvent {
  final String interval;

  RemoveFavoriteInterval(this.interval);
}

class UpdateDrawerSettings extends PreferencesEvent {
  final double width;
  final bool isOpen;
  final String? lastSelectedFeature;

  UpdateDrawerSettings({
    required this.width,
    required this.isOpen,
    this.lastSelectedFeature,
  });
}

class SetLastSelectedDrawingTool extends PreferencesEvent {
  final String group;
  final String tool;

  SetLastSelectedDrawingTool({required this.group, required this.tool});
}

class SetMagnetMode extends PreferencesEvent {
  final MagnetMode magnetMode;

  SetMagnetMode(this.magnetMode);
}

class SetDrawingModeLocked extends PreferencesEvent {
  final bool locked;

  SetDrawingModeLocked(this.locked);
}

class AddFavoriteDrawingTool extends PreferencesEvent {
  final String toolId;

  AddFavoriteDrawingTool(this.toolId);
}

class RemoveFavoriteDrawingTool extends PreferencesEvent {
  final String toolId;

  RemoveFavoriteDrawingTool(this.toolId);
}

class ReorderFavoriteDrawingTools extends PreferencesEvent {
  final List<String> orderedIds;

  ReorderFavoriteDrawingTools(this.orderedIds);
}

class SetFavoritePanelVisible extends PreferencesEvent {
  final bool visible;

  SetFavoritePanelVisible(this.visible);
}

class AddFavoriteIndicator extends PreferencesEvent {
  final String indicatorId;

  AddFavoriteIndicator(this.indicatorId);
}

class RemoveFavoriteIndicator extends PreferencesEvent {
  final String indicatorId;

  RemoveFavoriteIndicator(this.indicatorId);
}

class SetIndicatorPanelOverlayExpanded extends PreferencesEvent {
  final bool expanded;

  SetIndicatorPanelOverlayExpanded(this.expanded);
}

class SetLastVisitedTickerId extends PreferencesEvent {
  final String tickerId;

  SetLastVisitedTickerId(this.tickerId);
}