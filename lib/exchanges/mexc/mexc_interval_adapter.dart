import 'package:coinalarm/exchanges/core/adapters/exchange_interval_adapter.dart';

class MexcIntervalAdapter implements ExchangeIntervalAdapter {
  /// Canonical MEXC interval format (Min1, Min5, …).
  /// Used for both WebSocket subscriptions and the futures REST API.
  static const Map<String, String> _toExchange = {
    '1': 'Min1',
    '5': 'Min5',
    '15': 'Min15',
    '30': 'Min30',
    '60': 'Min60',
    '240': 'Hour4',
    '480': 'Hour8',
    'D': 'Day1',
    'W': 'Week1',
    'M': 'Month1',
  };

  /// Maps canonical MEXC intervals to the Binance-style strings that the
  /// MEXC spot REST endpoint (/api/v3/klines) actually accepts.
  /// 1m 1 minute
  // 5m 5 minute
  // 15m 15 minute
  // 30m 30 minute
  // 60m 60 minute
  // 4h 4 hour
  // 1d 1 day
  // 1W 1 week
  // 1M 1 month
  static const Map<String, String> _toSpotRest = {
    'Min1': '1m',
    'Min5': '5m',
    'Min15': '15m',
    'Min30': '30m',
    'Min60': '60m',
    'Hour4': '4h',
    'Hour8': '8h',
    'Day1': '1d',
    'Week1': '1W',
    'Month1': '1M',
  };

  static int spotCandleDurationMs(String spotRestInterval) {
    return switch (spotRestInterval) {
      '1m' => 60 * 1000,
      '5m' => 5 * 60 * 1000,
      '15m' => 15 * 60 * 1000,
      '30m' => 30 * 60 * 1000,
      '1h' => 60 * 60 * 1000,
      '4h' => 4 * 60 * 60 * 1000,
      '8h' => 8 * 60 * 60 * 1000,
      '1d' => 24 * 60 * 60 * 1000,
      '1w' => 7 * 24 * 60 * 60 * 1000,
      '1M' => 30 * 24 * 60 * 60 * 1000,
      _ => 60 * 1000,
    };
  }

  static final Map<String, String> _fromExchange =
      _toExchange.map((key, value) => MapEntry(value, key));

  @override
  String toExchangeValue(String intervalKey) {
    return _toExchange[intervalKey] ?? intervalKey;
  }

  @override
  String fromExchangeValue(String apiValue) {
    return _fromExchange[apiValue] ?? apiValue;
  }

  /// Convert a canonical MEXC interval (e.g. 'Min60') to the spot REST param
  /// (e.g. '1h'). Used only by MexcSpotService.
  static String toSpotRestValue(String mexcValue) {
    return _toSpotRest[mexcValue] ?? mexcValue;
  }

  static List<String> getSupportedIntervals() {
    return _toExchange.keys.toList();
  }
}
