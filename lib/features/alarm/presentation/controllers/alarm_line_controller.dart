import 'package:coinalarm/features/alarm/data/models/alarm.dart';
import 'package:coinalarm/features/alarm/presentation/bloc/alarm_bloc.dart';
import 'package:coinalarm/features/alarm/presentation/services/alarm_line_service.dart';
import 'package:financial_chart/financial_chart.dart';
import 'package:flutter/foundation.dart';

class AlarmLineController extends ChangeNotifier {
  final AlarmBloc _alarmBloc;
  final Map<String, GPolyLineMarker> _alarmMarkers = {};
  GPolyLineMarker? _selectedAlarmMarker;
  GPolyLineMarker? _hoveredAlarmMarker;
  String? _draggedAlarmId;
  double? _originalPrice;
  bool _isDisposed = false;

  AlarmLineController({required AlarmBloc alarmBloc}) : _alarmBloc = alarmBloc;

  Map<String, GPolyLineMarker> get alarmMarkers =>
      Map.unmodifiable(_alarmMarkers);
  GPolyLineMarker? get selectedAlarmMarker => _selectedAlarmMarker;
  GPolyLineMarker? get hoveredAlarmMarker => _hoveredAlarmMarker;

  String? get selectedAlarmId {
    if (_selectedAlarmMarker == null) return null;
    return AlarmLineService.getAlarmIdFromMarker(_selectedAlarmMarker!);
  }

  void syncAlarmLines({
    required GChart chart,
    required GDataSource<int, GData<int>> dataSource,
    required List<Alarm> alarms,
  }) {
    if (_isDisposed) return;

    final mainPanel = chart.panels.isNotEmpty ? chart.panels[0] : null;
    if (mainPanel == null || mainPanel.graphs.isEmpty) return;

    final mainGraph = mainPanel.graphs.firstWhere(
      (g) => g.id == 'ohlc',
      orElse: () => mainPanel.graphs[0],
    );
    final theme = chart.theme.overlayMarkerTheme;

    final currentAlarmIds = alarms.map((a) => a.id).toSet();
    final markerAlarmIds = _alarmMarkers.keys.toSet();

    for (final alarmId in markerAlarmIds) {
      if (!currentAlarmIds.contains(alarmId)) {
        final marker = _alarmMarkers[alarmId];
        if (marker != null) {
          mainGraph.removeMarker(marker);
          _alarmMarkers.remove(alarmId);
          if (_selectedAlarmMarker?.id == marker.id) {
            _selectedAlarmMarker = null;
          }
          if (_hoveredAlarmMarker?.id == marker.id) {
            _hoveredAlarmMarker = null;
          }
        }
      }
    }

    for (final alarm in alarms) {
      if (!alarm.isActive) continue;

      final existingMarker = _alarmMarkers[alarm.id];
      if (existingMarker != null) {
        if (_isMarkerInGraph(existingMarker, mainGraph)) {
          AlarmLineService.updateMarkerPrice(
            existingMarker,
            alarm.price,
            dataSource,
          );
          AlarmLineService.applyAlarmLineTheme(
            existingMarker,
            isHovered: _hoveredAlarmMarker?.id == existingMarker.id,
            isSelected: _selectedAlarmMarker?.id == existingMarker.id,
          );
        } else {
          _alarmMarkers.remove(alarm.id);
          if (_selectedAlarmMarker?.id == existingMarker.id) {
            _selectedAlarmMarker = null;
          }
          if (_hoveredAlarmMarker?.id == existingMarker.id) {
            _hoveredAlarmMarker = null;
          }
          final marker = AlarmLineService.createAlarmLineMarker(
            alarm: alarm,
            dataSource: dataSource,
            theme: theme,
            price: alarm.price,
          );
          _alarmMarkers[alarm.id] = marker;
          mainGraph.addMarker(marker);
        }
      } else {
        final marker = AlarmLineService.createAlarmLineMarker(
          alarm: alarm,
          dataSource: dataSource,
          theme: theme,
          price: alarm.price,
        );
        _alarmMarkers[alarm.id] = marker;
        mainGraph.addMarker(marker);
      }
    }

    _notifyIfNotDisposed();
  }

  bool _isMarkerInGraph(GPolyLineMarker marker, GGraph graph) {
    if (marker.id == null) return false;
    return graph.findMarker(marker.id!) != null;
  }

  void handleMarkerDragStart(GOverlayMarker marker) {
    if (_isDisposed) return;
    if (!AlarmLineService.isAlarmLineMarker(marker)) return;

    final alarmId = AlarmLineService.getAlarmIdFromMarker(marker);
    if (alarmId == null) return;

    final alarm = _alarmBloc.state.alarms.firstWhere(
      (a) => a.id == alarmId,
      orElse: () => throw StateError('Alarm not found'),
    );

    _draggedAlarmId = alarmId;
    _originalPrice = alarm.price;
    _selectedAlarmMarker = marker as GPolyLineMarker;
    AlarmLineService.applyAlarmLineTheme(
      _selectedAlarmMarker!,
      isSelected: true,
    );
    _notifyIfNotDisposed();
  }

  void handleMarkerDragUpdate(
    GOverlayMarker marker,
    GDataSource<int, GData<int>> dataSource,
  ) {
    if (_isDisposed) return;
    if (!AlarmLineService.isAlarmLineMarker(marker)) return;

    final alarmId = AlarmLineService.getAlarmIdFromMarker(marker);
    if (alarmId == null || alarmId != _draggedAlarmId) return;

    if (marker is GPolyLineMarker && marker.keyCoordinates.isNotEmpty) {
      final coord = marker.keyCoordinates[0];
      if (coord is GTimestampCoord) {
        final newPrice = coord.value;
        AlarmLineService.updateMarkerPrice(
          marker,
          newPrice,
          dataSource,
        );
        AlarmLineService.applyAlarmLineTheme(
          marker,
          isSelected: true,
        );
      }
    }
  }

  void handleMarkerDragEnd(GOverlayMarker marker) {
    if (_isDisposed) return;
    if (!AlarmLineService.isAlarmLineMarker(marker)) return;

    final alarmId = AlarmLineService.getAlarmIdFromMarker(marker);
    if (alarmId == null) return;

    if (marker is GPolyLineMarker && marker.keyCoordinates.isNotEmpty) {
      final coord = marker.keyCoordinates[0];
      if (coord is GTimestampCoord) {
        final newPrice = coord.value;

        double? originalPrice;
        if (_originalPrice != null && alarmId == _draggedAlarmId) {
          originalPrice = _originalPrice;
        } else {
          try {
            final alarm = _alarmBloc.state.alarms.firstWhere(
              (a) => a.id == alarmId,
            );
            originalPrice = alarm.price;
          } catch (e) {
            return;
          }
        }

        const tolerance = 0.0001;
        final priceDifference = (newPrice - originalPrice!).abs();
        if (priceDifference > tolerance) {
          _alarmBloc.add(UpdateAlarmPrice(
            id: alarmId,
            price: newPrice,
          ));
          _originalPrice = newPrice;
        }
      }
    }

    _draggedAlarmId = null;
    _notifyIfNotDisposed();
  }

  void handleMarkerSelect(GOverlayMarker? marker) {
    if (_isDisposed) return;

    if (_selectedAlarmMarker != null) {
      AlarmLineService.applyAlarmLineTheme(_selectedAlarmMarker!);
    }

    if (marker != null && AlarmLineService.isAlarmLineMarker(marker)) {
      final alarmId = AlarmLineService.getAlarmIdFromMarker(marker);
      if (alarmId != null) {
        try {
          final alarm = _alarmBloc.state.alarms.firstWhere(
            (a) => a.id == alarmId,
          );
          _draggedAlarmId = alarmId;
          _originalPrice = alarm.price;
        } catch (e) {
          _draggedAlarmId = null;
          _originalPrice = null;
        }
      }
      _selectedAlarmMarker = marker as GPolyLineMarker;
      AlarmLineService.applyAlarmLineTheme(
        _selectedAlarmMarker!,
        isSelected: true,
      );
    } else {
      _selectedAlarmMarker = null;
      _draggedAlarmId = null;
      _originalPrice = null;
    }

    _notifyIfNotDisposed();
  }

  void handleMarkerHover(GOverlayMarker? marker) {
    if (_isDisposed) return;

    if (_hoveredAlarmMarker != null &&
        _hoveredAlarmMarker != _selectedAlarmMarker) {
      AlarmLineService.applyAlarmLineTheme(
        _hoveredAlarmMarker!,
        isSelected: _selectedAlarmMarker?.id == _hoveredAlarmMarker?.id,
      );
    }

    if (marker != null && AlarmLineService.isAlarmLineMarker(marker)) {
      _hoveredAlarmMarker = marker as GPolyLineMarker;
      if (_hoveredAlarmMarker != _selectedAlarmMarker) {
        AlarmLineService.applyAlarmLineTheme(
          _hoveredAlarmMarker!,
          isHovered: true,
        );
      }
    } else {
      _hoveredAlarmMarker = null;
    }

    _notifyIfNotDisposed();
  }

  void clearAlarmLines(GChart chart) {
    if (_isDisposed) return;

    final mainPanel = chart.panels.isNotEmpty ? chart.panels[0] : null;
    if (mainPanel == null || mainPanel.graphs.isEmpty) return;

    final mainGraph = mainPanel.graphs.firstWhere(
      (g) => g.id == 'ohlc',
      orElse: () => mainPanel.graphs[0],
    );

    for (final marker in _alarmMarkers.values) {
      mainGraph.removeMarker(marker);
    }

    _alarmMarkers.clear();
    _selectedAlarmMarker = null;
    _hoveredAlarmMarker = null;
    _draggedAlarmId = null;
    _originalPrice = null;
    _notifyIfNotDisposed();
  }

  void _notifyIfNotDisposed() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _alarmMarkers.clear();
    _selectedAlarmMarker = null;
    _hoveredAlarmMarker = null;
    _draggedAlarmId = null;
    _originalPrice = null;
    super.dispose();
  }
}
