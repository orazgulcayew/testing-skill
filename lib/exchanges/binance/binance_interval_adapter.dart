import 'package:coinalarm/exchanges/core/adapters/exchange_interval_adapter.dart';

/// Binance-specific interval adapter
class BinanceIntervalAdapter implements ExchangeIntervalAdapter {
  static const Map<String, String> _toExchange = {
    '1s': '1s',
    '1': '1m',
    '3': '3m',
    '5': '5m',
    '15': '15m',
    '30': '30m',
    '60': '1h',
    '120': '2h',
    '240': '4h',
    '360': '6h',
    '480': '8h',
    '720': '12h',
    'D': '1d',
    '3D': '3d',
    'W': '1w',
    'M': '1M',
  };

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

  /// Get all supported interval keys for Binance
  static List<String> getSupportedIntervals() {
    return _toExchange.keys.toList();
  }
}
