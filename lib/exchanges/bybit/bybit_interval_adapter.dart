import 'package:coinalarm/exchanges/core/adapters/exchange_interval_adapter.dart';

/// Bybit-specific interval adapter
class BybitIntervalAdapter implements ExchangeIntervalAdapter {
  static const Map<String, String> _toExchange = {
    '1': '1',
    '3': '3',
    '5': '5',
    '15': '15',
    '30': '30',
    '60': '60',
    '120': '120',
    '240': '240',
    '360': '360',
    '720': '720',
    'D': 'D',
    'W': 'W',
    'M': 'M',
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

  /// Get all supported interval keys for Bybit
  static List<String> getSupportedIntervals() {
    return _toExchange.keys.toList();
  }
}
