import 'package:coinalarm/exchanges/binance/binance_interval_adapter.dart';
import 'package:coinalarm/exchanges/bybit/bybit_interval_adapter.dart';
import 'package:coinalarm/exchanges/core/models/chart_interval.dart';
import 'package:coinalarm/exchanges/core/models/exchange_info.dart';
import 'package:coinalarm/exchanges/mexc/mexc_interval_adapter.dart';
import 'package:coinalarm/exchanges/okx/okx_interval_adapter.dart';
import 'package:coinalarm/exchanges/upbit/upbit_interval_adapter.dart';

/// Base interface for exchange-specific interval adapters
abstract class ExchangeIntervalAdapter {
  /// Convert a standard interval key to an exchange-specific API value
  String toExchangeValue(String intervalKey);

  /// Convert an exchange-specific API value to a standard interval key
  String fromExchangeValue(String apiValue);
}

/// Registry for exchange-specific interval adapters
class ChartIntervalRegistry {
  static final Map<Exchange, ExchangeIntervalAdapter> _adapters = {};
  static final ExchangeIntervalAdapter _defaultAdapter =
      DefaultIntervalAdapter();

  /// Register an adapter for a specific exchange
  static void registerAdapter(
      Exchange exchange, ExchangeIntervalAdapter adapter) {
    _adapters[exchange] = adapter;
  }

  /// Get the appropriate adapter for an exchange
  static ExchangeIntervalAdapter getAdapterForExchange(Exchange exchange) {
    return _adapters[exchange] ?? _defaultAdapter;
  }

  /// Get all supported interval keys for a specific exchange
  static List<String> getSupportedIntervals(Exchange exchange) {
    switch (exchange) {
      case Exchange.binance:
        return BinanceIntervalAdapter.getSupportedIntervals();
      case Exchange.bybit:
        return BybitIntervalAdapter.getSupportedIntervals();
      case Exchange.okx:
        return OkxIntervalAdapter.getSupportedIntervals();
      case Exchange.mexc:
        return MexcIntervalAdapter.getSupportedIntervals();
      case Exchange.upbit:
        return UpbitIntervalAdapter.getSupportedIntervals();
    }
  }

  /// Find the closest supported interval for an exchange given a target interval
  /// Returns the target interval if it's supported, otherwise returns the closest supported one
  static ChartInterval? findClosestSupportedInterval(
    Exchange exchange,
    ChartInterval targetInterval,
  ) {
    final supportedKeys = getSupportedIntervals(exchange);
    final supportedIntervals = supportedKeys
        .map((key) => ChartInterval.registry[key])
        .whereType<ChartInterval>()
        .toList();

    if (supportedIntervals.isEmpty) {
      return null;
    }

    if (supportedKeys.contains(targetInterval.key)) {
      return targetInterval;
    }

    ChartInterval closest = supportedIntervals.first;
    int minDifference = (closest.intervalMs - targetInterval.intervalMs).abs();

    for (final interval in supportedIntervals.skip(1)) {
      final difference =
          (interval.intervalMs - targetInterval.intervalMs).abs();

      if (difference < minDifference ||
          (difference == minDifference &&
              interval.intervalMs < closest.intervalMs)) {
        minDifference = difference;
        closest = interval;
      }
    }

    return closest;
  }
}

/// Default adapter that uses standard interval keys as API values
class DefaultIntervalAdapter implements ExchangeIntervalAdapter {
  @override
  String toExchangeValue(String intervalKey) => intervalKey;

  @override
  String fromExchangeValue(String apiValue) => apiValue;
}
