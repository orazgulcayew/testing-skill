import 'package:coinalarm/exchanges/core/adapters/exchange_interval_adapter.dart';

class UpbitIntervalAdapter implements ExchangeIntervalAdapter {
  // Values are URL path segments used in /v1/candles/{segment}
  static const Map<String, String> _toExchange = {
    '1': 'minutes/1',
    '3': 'minutes/3',
    '5': 'minutes/5',
    '15': 'minutes/15',
    '30': 'minutes/30',
    '60': 'minutes/60',
    '240': 'minutes/240',
    'D': 'days',
    'W': 'weeks',
    'M': 'months',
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
