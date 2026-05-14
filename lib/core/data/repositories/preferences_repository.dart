import 'package:coinalarm/features/chart/drawing/models/magnet_mode.dart';

import '../../services/preferences_service.dart';
import '../models/preferences_model.dart';

/// Repository for managing user preferences
class PreferencesRepository {
  static const String _preferencesKey = 'user_preferences';

  final PreferencesService _preferencesService;

  /// In-memory cache of the current preferences
  PreferencesModel? _cachedPreferences;

  PreferencesRepository(this._preferencesService);

  /// Get the current preferences
  PreferencesModel getPreferences() {
    if (_cachedPreferences != null) {
      return _cachedPreferences!;
    }

    final json = _preferencesService.getJson(_preferencesKey);
    if (json == null) {
      _cachedPreferences = PreferencesModel();
      return _cachedPreferences!;
    }

    _cachedPreferences = PreferencesModel.fromJson(json);
    return _cachedPreferences!;
  }

  /// Save preferences to persistent storage
  Future<void> savePreferences(PreferencesModel preferences) async {
    _cachedPreferences = preferences;
    await _preferencesService.setJson(_preferencesKey, preferences.toJson());
  }

  /// Update the last selected interval
  Future<void> setLastInterval(String interval) async {
    final prefs = getPreferences();
    await savePreferences(
      prefs.copyWith(lastInterval: interval),
    );
  }

  /// Update drawer settings
  Future<void> setDrawerSettings({
    required double width,
    required bool isOpen,
    String? lastSelectedFeature,
  }) async {
    final prefs = getPreferences();
    await savePreferences(
      prefs.copyWith(
        drawerWidth: width,
        isDrawerOpen: isOpen,
        lastSelectedFeature: lastSelectedFeature,
        clearLastSelectedFeature: lastSelectedFeature == null,
      ),
    );
  }

  /// Add an interval to favorites
  Future<void> addFavoriteInterval(String interval) async {
    final prefs = getPreferences();
    if (prefs.favoriteIntervals.contains(interval)) return;

    final newFavorites = List<String>.from(prefs.favoriteIntervals)
      ..add(interval);
    await savePreferences(
      prefs.copyWith(favoriteIntervals: newFavorites),
    );
  }

  /// Set the last selected drawing tool for a group
  Future<void> setLastSelectedDrawingTool(
      {required String group, required String tool}) async {
    final prefs = getPreferences();
    final newTools = Map<String, String>.from(prefs.lastSelectedDrawingTools);
    newTools[group] = tool;
    await savePreferences(
      prefs.copyWith(lastSelectedDrawingTools: newTools),
    );
  }

  /// Save the drawing properties panel position
  Future<void> setDrawingPropertiesPanelPosition(
      {required double x, required double y}) async {
    final prefs = getPreferences();
    await savePreferences(
      prefs.copyWith(
        drawingPropertiesPanelPosition: {'x': x, 'y': y},
      ),
    );
  }

  /// Get the drawing properties panel position
  Map<String, double>? getDrawingPropertiesPanelPosition() {
    final prefs = getPreferences();
    return prefs.drawingPropertiesPanelPosition;
  }

  /// Update the last selected watchlist ID
  Future<void> setLastSelectedWatchlistId(String? watchlistId) async {
    final prefs = getPreferences();
    await savePreferences(
      prefs.copyWith(
        lastSelectedWatchlistId: watchlistId,
        clearLastSelectedWatchlistId: watchlistId == null,
      ),
    );
  }

  /// Update the last visited ticker ID
  Future<void> setLastVisitedTickerId(String tickerId) async {
    final prefs = getPreferences();
    await savePreferences(
      prefs.copyWith(lastVisitedTickerId: tickerId),
    );
  }

  /// Remove an interval from favorites
  Future<void> removeFavoriteInterval(String interval) async {
    final prefs = getPreferences();
    if (!prefs.favoriteIntervals.contains(interval)) return;

    final newFavorites = List<String>.from(prefs.favoriteIntervals)
      ..remove(interval);

    await savePreferences(
      prefs.copyWith(favoriteIntervals: newFavorites),
    );
  }

  /// Set the magnet mode for drawing tools
  Future<void> setMagnetMode(MagnetMode magnetMode) async {
    final prefs = getPreferences();
    await savePreferences(
      prefs.copyWith(magnetMode: magnetMode),
    );
  }

  /// Set the drawing mode lock state
  Future<void> setDrawingModeLocked(bool locked) async {
    final prefs = getPreferences();
    await savePreferences(
      prefs.copyWith(isDrawingModeLocked: locked),
    );
  }

  /// Add a drawing tool to favorites
  Future<void> addFavoriteDrawingTool(String toolId) async {
    final prefs = getPreferences();
    if (prefs.favoriteDrawingTools.contains(toolId)) return;

    final newFavorites = List<String>.from(prefs.favoriteDrawingTools)
      ..add(toolId);
    await savePreferences(
      prefs.copyWith(
        favoriteDrawingTools: newFavorites,
        isFavoritePanelVisible:
            true, // Automatically show panel when adding a favorite
      ),
    );
  }

  /// Remove a drawing tool from favorites
  Future<void> removeFavoriteDrawingTool(String toolId) async {
    final prefs = getPreferences();
    if (!prefs.favoriteDrawingTools.contains(toolId)) return;

    final newFavorites = List<String>.from(prefs.favoriteDrawingTools)
      ..remove(toolId);
    await savePreferences(
      prefs.copyWith(favoriteDrawingTools: newFavorites),
    );
  }

  /// Reorder favorite drawing tools
  Future<void> reorderFavoriteDrawingTools(List<String> orderedIds) async {
    final prefs = getPreferences();
    await savePreferences(
      prefs.copyWith(favoriteDrawingTools: orderedIds),
    );
  }

  /// Save the favorite drawing tools panel position
  Future<void> setFavoriteDrawingToolsPanelPosition(
      {required double x, required double y}) async {
    final prefs = getPreferences();
    await savePreferences(
      prefs.copyWith(
        favoriteDrawingToolsPanelPosition: {'x': x, 'y': y},
      ),
    );
  }

  /// Get the favorite drawing tools panel position
  Map<String, double>? getFavoriteDrawingToolsPanelPosition() {
    final prefs = getPreferences();
    return prefs.favoriteDrawingToolsPanelPosition;
  }

  /// Set the favorite panel visibility
  Future<void> setFavoritePanelVisible(bool visible) async {
    final prefs = getPreferences();
    await savePreferences(
      prefs.copyWith(isFavoritePanelVisible: visible),
    );
  }

  /// Add an indicator to favorites
  Future<void> addFavoriteIndicator(String indicatorId) async {
    final prefs = getPreferences();
    if (prefs.favoriteIndicators.contains(indicatorId)) return;

    final newFavorites = List<String>.from(prefs.favoriteIndicators)
      ..add(indicatorId);
    await savePreferences(
      prefs.copyWith(favoriteIndicators: newFavorites),
    );
  }

  /// Remove an indicator from favorites
  Future<void> removeFavoriteIndicator(String indicatorId) async {
    final prefs = getPreferences();
    if (!prefs.favoriteIndicators.contains(indicatorId)) return;

    final newFavorites = List<String>.from(prefs.favoriteIndicators)
      ..remove(indicatorId);
    await savePreferences(
      prefs.copyWith(favoriteIndicators: newFavorites),
    );
  }

  /// Set the indicator panel overlay expanded state
  Future<void> setIndicatorPanelOverlayExpanded(bool expanded) async {
    final prefs = getPreferences();
    await savePreferences(
      prefs.copyWith(isIndicatorPanelOverlayExpanded: expanded),
    );
  }

  /// Clear all preferences
  Future<void> clearPreferences() async {
    _cachedPreferences = PreferencesModel();
    await _preferencesService.remove(_preferencesKey);
  }
}
