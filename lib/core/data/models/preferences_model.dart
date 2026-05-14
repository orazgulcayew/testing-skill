import '../../../features/chart/drawing/models/magnet_mode.dart';

/// Model class for user preferences
class PreferencesModel {
  static const List<String> defaultFavorites = [
    '1',
    '15',
    '30',
    '60',
    '240',
    'D'
  ];

  static const String defaultChartTickerId =
      '27393c2b-e30f-425f-b689-0559f0c67bd5';

  /// The last selected interval key
  final String lastInterval;

  /// List of favorite interval keys
  final List<String> favoriteIntervals;

  /// Width of the drawer in pixels
  final double drawerWidth;

  /// Whether the drawer is open
  final bool isDrawerOpen;

  /// The last selected feature in the drawer
  final String? lastSelectedFeature;

  /// Map of last selected drawing tools for each group
  final Map<String, String> lastSelectedDrawingTools;

  /// Position of the drawing properties panel (x, y coordinates)
  final Map<String, double>? drawingPropertiesPanelPosition;

  /// List of favorite drawing tool IDs in order
  final List<String> favoriteDrawingTools;

  /// Position of the favorite drawing tools panel (x, y coordinates)
  final Map<String, double>? favoriteDrawingToolsPanelPosition;

  /// The last selected watchlist ID
  final String? lastSelectedWatchlistId;

  /// The last visited ticker ID for chart navigation
  final String lastVisitedTickerId;

  /// The magnet mode for drawing tools
  final MagnetMode magnetMode;

  /// Whether drawing mode is locked (tool stays active after completing a drawing)
  final bool isDrawingModeLocked;

  /// Whether the favorite drawing tools panel is visible
  final bool isFavoritePanelVisible;

  /// List of favorite indicator IDs
  final List<String> favoriteIndicators;

  /// Whether the indicator panel overlay is expanded
  final bool isIndicatorPanelOverlayExpanded;

  /// Constructor with default values
  PreferencesModel({
    this.lastInterval = '60',
    List<String>? favoriteIntervals,
    this.drawerWidth = 320,
    this.isDrawerOpen = false,
    this.lastSelectedFeature,
    Map<String, String>? lastSelectedDrawingTools,
    this.drawingPropertiesPanelPosition,
    List<String>? favoriteDrawingTools,
    this.favoriteDrawingToolsPanelPosition,
    this.lastSelectedWatchlistId,
    this.lastVisitedTickerId = defaultChartTickerId,
    this.magnetMode = MagnetMode.off,
    this.isDrawingModeLocked = false,
    this.isFavoritePanelVisible = true,
    List<String>? favoriteIndicators,
    this.isIndicatorPanelOverlayExpanded = true,
  })  : favoriteIntervals = favoriteIntervals ?? defaultFavorites,
        lastSelectedDrawingTools = lastSelectedDrawingTools ?? {},
        favoriteDrawingTools = favoriteDrawingTools ?? [],
        favoriteIndicators = favoriteIndicators ?? [];

  /// Create a model from a JSON map
  factory PreferencesModel.fromJson(Map<String, dynamic> json) {
    return PreferencesModel(
      lastInterval: json['lastInterval'] as String? ?? '60',
      favoriteIntervals: (json['favoriteIntervals'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          defaultFavorites,
      drawerWidth: (json['drawerWidth'] as num?)?.toDouble() ?? 320,
      isDrawerOpen: json['isDrawerOpen'] as bool? ?? false,
      lastSelectedFeature: json['lastSelectedFeature'] as String?,
      lastSelectedDrawingTools:
          (json['lastSelectedDrawingTools'] as Map<String, dynamic>?)
              ?.map((key, value) => MapEntry(key, value.toString())),
      drawingPropertiesPanelPosition:
          (json['drawingPropertiesPanelPosition'] as Map<String, dynamic>?)
              ?.map((key, value) => MapEntry(key, (value as num).toDouble())),
      favoriteDrawingTools: (json['favoriteDrawingTools'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      favoriteDrawingToolsPanelPosition:
          (json['favoriteDrawingToolsPanelPosition'] as Map<String, dynamic>?)
              ?.map((key, value) => MapEntry(key, (value as num).toDouble())),
      lastSelectedWatchlistId: json['lastSelectedWatchlistId'] as String?,
      lastVisitedTickerId:
          json['lastVisitedTickerId'] as String? ?? defaultChartTickerId,
      magnetMode: json['magnetMode'] != null
          ? MagnetMode.fromJson(json['magnetMode'] as String)
          : MagnetMode.off,
      isDrawingModeLocked: json['isDrawingModeLocked'] as bool? ?? false,
      isFavoritePanelVisible: json['isFavoritePanelVisible'] as bool? ?? true,
      favoriteIndicators: (json['favoriteIndicators'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      isIndicatorPanelOverlayExpanded:
          json['isIndicatorPanelOverlayExpanded'] as bool? ?? true,
    );
  }

  /// Convert the model to a JSON map
  Map<String, dynamic> toJson() => {
        'lastInterval': lastInterval,
        'favoriteIntervals': favoriteIntervals,
        'drawerWidth': drawerWidth,
        'isDrawerOpen': isDrawerOpen,
        'lastSelectedFeature': lastSelectedFeature,
        'lastSelectedDrawingTools': lastSelectedDrawingTools,
        'drawingPropertiesPanelPosition': drawingPropertiesPanelPosition,
        'favoriteDrawingTools': favoriteDrawingTools,
        'favoriteDrawingToolsPanelPosition': favoriteDrawingToolsPanelPosition,
        'lastSelectedWatchlistId': lastSelectedWatchlistId,
        'lastVisitedTickerId': lastVisitedTickerId,
        'magnetMode': magnetMode.toJson(),
        'isDrawingModeLocked': isDrawingModeLocked,
        'isFavoritePanelVisible': isFavoritePanelVisible,
        'favoriteIndicators': favoriteIndicators,
        'isIndicatorPanelOverlayExpanded': isIndicatorPanelOverlayExpanded,
      };

  /// Create a copy of the model with updated values
  PreferencesModel copyWith({
    String? lastInterval,
    List<String>? favoriteIntervals,
    double? drawerWidth,
    bool? isDrawerOpen,
    String? lastSelectedFeature,
    bool clearLastSelectedFeature = false,
    Map<String, String>? lastSelectedDrawingTools,
    Map<String, double>? drawingPropertiesPanelPosition,
    List<String>? favoriteDrawingTools,
    Map<String, double>? favoriteDrawingToolsPanelPosition,
    String? lastSelectedWatchlistId,
    bool clearLastSelectedWatchlistId = false,
    String? lastVisitedTickerId,
    bool clearLastVisitedTickerId = false,
    MagnetMode? magnetMode,
    bool? isDrawingModeLocked,
    bool? isFavoritePanelVisible,
    List<String>? favoriteIndicators,
    bool? isIndicatorPanelOverlayExpanded,
  }) {
    return PreferencesModel(
      lastInterval: lastInterval ?? this.lastInterval,
      favoriteIntervals: favoriteIntervals ?? this.favoriteIntervals,
      drawerWidth: drawerWidth ?? this.drawerWidth,
      isDrawerOpen: isDrawerOpen ?? this.isDrawerOpen,
      lastSelectedFeature: clearLastSelectedFeature
          ? null
          : lastSelectedFeature ?? this.lastSelectedFeature,
      lastSelectedDrawingTools:
          lastSelectedDrawingTools ?? this.lastSelectedDrawingTools,
      drawingPropertiesPanelPosition:
          drawingPropertiesPanelPosition ?? this.drawingPropertiesPanelPosition,
      favoriteDrawingTools: favoriteDrawingTools ?? this.favoriteDrawingTools,
      favoriteDrawingToolsPanelPosition: favoriteDrawingToolsPanelPosition ??
          this.favoriteDrawingToolsPanelPosition,
      lastSelectedWatchlistId: clearLastSelectedWatchlistId
          ? null
          : lastSelectedWatchlistId ?? this.lastSelectedWatchlistId,
      lastVisitedTickerId: clearLastVisitedTickerId
          ? defaultChartTickerId
          : lastVisitedTickerId ?? this.lastVisitedTickerId,
      magnetMode: magnetMode ?? this.magnetMode,
      isDrawingModeLocked: isDrawingModeLocked ?? this.isDrawingModeLocked,
      isFavoritePanelVisible:
          isFavoritePanelVisible ?? this.isFavoritePanelVisible,
      favoriteIndicators: favoriteIndicators ?? this.favoriteIndicators,
      isIndicatorPanelOverlayExpanded: isIndicatorPanelOverlayExpanded ??
          this.isIndicatorPanelOverlayExpanded,
    );
  }

  @override
  String toString() =>
      'PreferencesModel(lastInterval: $lastInterval, favoriteIntervals: $favoriteIntervals, drawerWidth: $drawerWidth, isDrawerOpen: $isDrawerOpen, lastSelectedFeature: $lastSelectedFeature, lastSelectedDrawingTools: $lastSelectedDrawingTools)';
}
