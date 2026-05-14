import 'package:coinalarm/exchanges/core/adapters/exchange_interval_adapter.dart';

class OkxIntervalAdapter implements ExchangeIntervalAdapter {
  static const Map<String, String> _toExchange = {
    '1s': '1s',
    '1': '1m',
    '3': '3m',
    '5': '5m',
    '15': '15m',
    '30': '30m',
    '60': '1H',
    '120': '2H',
    '240': '4H',
    '360': '6H',
    '720': '12H',
    'D': '1D',
    '2D': '2D',
    '3D': '3D',
    'W': '1W',
    'M': '1M',
    '3M': '3M',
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

  static List<String> getSupportedIntervals() {
    return _toExchange.keys.toList();
  }
}
