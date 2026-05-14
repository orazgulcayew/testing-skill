import 'package:coinalarm/config/theme/app_colors.dart';
import 'package:coinalarm/features/alarm/data/models/alarm.dart';
import 'package:financial_chart/financial_chart.dart';
import 'package:flutter/material.dart';

class AlarmLineService {
  static const String _alarmMarkerPrefix = 'alarm-line-';
  static const Color _alarmLineColor = Color.fromARGB(186, 1, 156, 81);
  static const Color _alarmLineSelectedColor = AppColors.candleGreenColor;

  static GPolyLineMarker createAlarmLineMarker({
    required Alarm alarm,
    required GDataSource<int, GData<int>> dataSource,
    required GOverlayMarkerTheme theme,
    required double price,
  }) {
    final firstPoint = dataSource.dataList.isNotEmpty
        ? dataSource.dataList.first.pointValue
        : DateTime.now().millisecondsSinceEpoch;

    final coord = GTimestampCoord(
      timestamp: firstPoint,
      value: price,
      dataSource: dataSource,
    );

    final marker = GPolyLineMarker(
      id: '$_alarmMarkerPrefix${alarm.id}',
      coordinates: [coord],
      theme: theme.copyWith(
        markerStyle: theme.markerStyle.copyWith(
          strokeColor: _alarmLineColor,
          strokeWidth: 1,
          dash: [6, 6],
        ),
      ),
      scaleHandler: GHorizontalLineDrawingHandler(),
      render: GAlarmLineMarkerRender(),
      hitTestMode: GHitTestMode.border,
    );
    marker.locked = false;

    return marker;
  }

  static void updateMarkerPrice(
    GPolyLineMarker marker,
    double newPrice,
    GDataSource<int, GData<int>> dataSource,
  ) {
    if (marker.keyCoordinates.isEmpty) return;

    final firstPoint = dataSource.dataList.isNotEmpty
        ? dataSource.dataList.first.pointValue
        : DateTime.now().millisecondsSinceEpoch;

    marker.keyCoordinates[0] = GTimestampCoord(
      timestamp: firstPoint,
      value: newPrice,
      dataSource: dataSource,
    );
  }

  static void applyAlarmLineTheme(
    GPolyLineMarker marker, {
    bool isHovered = false,
    bool isSelected = false,
  }) {
    Color lineColor = _alarmLineColor;
    if (isSelected) {
      lineColor = _alarmLineSelectedColor;
    }

    final currentTheme = marker.theme;
    if (currentTheme != null) {
      marker.theme = currentTheme.copyWith(
        markerStyle: currentTheme.markerStyle.copyWith(
          strokeColor: lineColor,
          strokeWidth: 1,
          dash: [6, 6],
        ),
      );
    }
  }

  static bool isAlarmLineMarker(GOverlayMarker marker) {
    return marker.id?.startsWith(_alarmMarkerPrefix) ?? false;
  }

  static String? getAlarmIdFromMarker(GOverlayMarker marker) {
    if (!isAlarmLineMarker(marker)) return null;
    final id = marker.id;
    if (id == null) return null;
    return id.substring(_alarmMarkerPrefix.length);
  }
}
