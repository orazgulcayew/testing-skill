import 'package:coinalarm/config/constants/time_intervals.dart';
import 'package:coinalarm/exchanges/core/adapters/exchange_interval_adapter.dart';
import 'package:coinalarm/exchanges/core/models/exchange_info.dart';

/// Represents a chart time interval with standardized properties
class ChartInterval {
  /// Display name for the interval (e.g. "1m", "1h", "1d")
  final String name;

  /// Full display name for the interval (e.g. "1 minute", "1 hour", "1 day")
  final String fullName;

  /// Duration of the interval in milliseconds
  final int intervalMs;

  /// Standard key used for identifying this interval
  final String key;

  const ChartInterval({
    required this.name,
    required this.fullName,
    required this.intervalMs,
    required this.key,
  });

  @override
  String toString() {
    return 'ChartInterval(name: $name, fullName: $fullName, intervalMs: $intervalMs, key: $key)';
  }

  String get fullNameKey {
    switch (key) {
      case '1s':
        return 'chart.intervals.1second';
      case '1':
        return 'chart.intervals.1minute';
      case '3':
        return 'chart.intervals.3minutes';
      case '5':
        return 'chart.intervals.5minutes';
      case '15':
        return 'chart.intervals.15minutes';
      case '30':
        return 'chart.intervals.30minutes';
      case '60':
        return 'chart.intervals.1hour';
      case '120':
        return 'chart.intervals.2hours';
      case '240':
        return 'chart.intervals.4hours';
      case '360':
        return 'chart.intervals.6hours';
      case '480':
        return 'chart.intervals.8hours';
      case '720':
        return 'chart.intervals.12hours';
      case 'D':
        return 'chart.intervals.1day';
      case '2D':
        return 'chart.intervals.2days';
      case '3D':
        return 'chart.intervals.3days';
      case 'W':
        return 'chart.intervals.1week';
      case 'M':
        return 'chart.intervals.1month';
      case '3M':
        return 'chart.intervals.3months';
      default:
        return 'chart.intervals.1minute';
    }
  }

  String get nameKey {
    switch (key) {
      case '1s':
        return 'chart.intervals.short1s';
      case '1':
        return 'chart.intervals.short1m';
      case '3':
        return 'chart.intervals.short3m';
      case '5':
        return 'chart.intervals.short5m';
      case '15':
        return 'chart.intervals.short15m';
      case '30':
        return 'chart.intervals.short30m';
      case '60':
        return 'chart.intervals.short1h';
      case '120':
        return 'chart.intervals.short2h';
      case '240':
        return 'chart.intervals.short4h';
      case '360':
        return 'chart.intervals.short6h';
      case '480':
        return 'chart.intervals.short8h';
      case '720':
        return 'chart.intervals.short12h';
      case 'D':
        return 'chart.intervals.short1d';
      case '2D':
        return 'chart.intervals.short2d';
      case '3D':
        return 'chart.intervals.short3d';
      case 'W':
        return 'chart.intervals.short1w';
      case 'M':
        return 'chart.intervals.short1M';
      case '3M':
        return 'chart.intervals.short3M';
      default:
        return 'chart.intervals.short1m';
    }
  }

  String getApiValueForExchange(Exchange exchange) {
    final adapter = ChartIntervalRegistry.getAdapterForExchange(exchange);
    return adapter.toExchangeValue(key);
  }

  /// Registry of all standard intervals
  static final Map<String, ChartInterval> registry = {
    '1s': const ChartInterval(
      name: '1s',
      fullName: '1 second',
      intervalMs: TimeIntervals.oneSecondMs,
      key: '1s',
    ),
    '1': const ChartInterval(
      name: '1m',
      fullName: '1 minute',
      intervalMs: TimeIntervals.oneMinuteMs,
      key: '1',
    ),
    '3': const ChartInterval(
      name: '3m',
      fullName: '3 minutes',
      intervalMs: TimeIntervals.threeMinutesMs,
      key: '3',
    ),
    '5': const ChartInterval(
      name: '5m',
      fullName: '5 minutes',
      intervalMs: TimeIntervals.fiveMinutesMs,
      key: '5',
    ),
    '15': const ChartInterval(
      name: '15m',
      fullName: '15 minutes',
      intervalMs: TimeIntervals.fifteenMinutesMs,
      key: '15',
    ),
    '30': const ChartInterval(
      name: '30m',
      fullName: '30 minutes',
      intervalMs: TimeIntervals.thirtyMinutesMs,
      key: '30',
    ),
    '60': const ChartInterval(
      name: '1h',
      fullName: '1 hour',
      intervalMs: TimeIntervals.oneHourMs,
      key: '60',
    ),
    '120': const ChartInterval(
      name: '2h',
      fullName: '2 hours',
      intervalMs: TimeIntervals.twoHoursMs,
      key: '120',
    ),
    '240': const ChartInterval(
      name: '4h',
      fullName: '4 hours',
      intervalMs: TimeIntervals.fourHoursMs,
      key: '240',
    ),
    '360': const ChartInterval(
      name: '6h',
      fullName: '6 hours',
      intervalMs: TimeIntervals.sixHoursMs,
      key: '360',
    ),
    '480': const ChartInterval(
      name: '8h',
      fullName: '8 hours',
      intervalMs: TimeIntervals.eightHoursMs,
      key: '480',
    ),
    '720': const ChartInterval(
      name: '12h',
      fullName: '12 hours',
      intervalMs: TimeIntervals.twelveHoursMs,
      key: '720',
    ),
    'D': const ChartInterval(
      name: '1d',
      fullName: '1 day',
      intervalMs: TimeIntervals.oneDayMs,
      key: 'D',
    ),
    '2D': const ChartInterval(
      name: '2d',
      fullName: '2 days',
      intervalMs: TimeIntervals.twoDaysMs,
      key: '2D',
    ),
    '3D': const ChartInterval(
      name: '3d',
      fullName: '3 days',
      intervalMs: TimeIntervals.threeDaysMs,
      key: '3D',
    ),
    'W': const ChartInterval(
      name: '1w',
      fullName: '1 week',
      intervalMs: TimeIntervals.oneWeekMs,
      key: 'W',
    ),
    'M': const ChartInterval(
      name: '1M',
      fullName: '1 month',
      intervalMs: TimeIntervals.oneMonthMs,
      key: 'M',
    ),
    '3M': const ChartInterval(
      name: '3M',
      fullName: '3 months',
      intervalMs: TimeIntervals.threeMonthsMs,
      key: '3M',
    ),
  };

  /// Get an interval by its standard key
  static ChartInterval? fromKey(String key) {
    return registry[key];
  }

  /// Get an interval from an exchange-specific API value
  static ChartInterval? fromExchangeValue(Exchange exchange, String apiValue) {
    final adapter = ChartIntervalRegistry.getAdapterForExchange(exchange);
    final standardKey = adapter.fromExchangeValue(apiValue);
    return registry[standardKey];
  }
}
