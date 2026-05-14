import 'dart:async';
import 'dart:convert';

import 'package:coinalarm/config/utils/log_helpers.dart';
import 'package:coinalarm/exchanges/core/models/exchange_info.dart';
import 'package:coinalarm/exchanges/core/websocket/exchange_websocket_service.dart';
import 'package:coinalarm/exchanges/mexc/mexc_futures_service.dart';
import 'package:coinalarm/exchanges/mexc/mexc_interval_adapter.dart';
import 'package:coinalarm/features/chart/data/models/candlestick.dart';

/// MEXC futures (perpetual contract) kline WebSocket service.
/// Endpoint: wss://contract.mexc.com/edge
/// Subscribe: { "method": "sub.kline", "param": { "symbol": "BTC_USDT", "interval": "Min60" }, "gzip": false }
/// Push: { "channel": "push.kline", "data": { "t": ..., "o": ..., "h": ..., "l": ..., "c": ..., "a": ... } }
class MexcFuturesWebSocketService extends BaseWebSocketService {
  Timer? _pingTimer;
  Timer? _reconnectTimer;
  bool _isConnecting = false;
  final MexcIntervalAdapter _intervalAdapter = MexcIntervalAdapter();

  @override
  Exchange get exchange => Exchange.mexc;

  @override
  MarketCategory get marketCategory => MarketCategory.futures;

  @override
  String get baseWsUrl => 'wss://contract.mexc.com/edge';

  @override
  String getWebSocketUrl(String symbol, String interval) => baseWsUrl;

  @override
  dynamic getSubscriptionMessage(String symbol, String interval) {
    final mexcSymbol = MexcFuturesService.normalizeSymbol(symbol);
    final mexcInterval = _intervalAdapter.toExchangeValue(interval);
    return {
      'method': 'sub.kline',
      'param': {
        'symbol': mexcSymbol,
        'interval': mexcInterval,
      },
      'gzip': false,
    };
  }

  @override
  void startPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      try {
        channel?.sink.add(jsonEncode({'method': 'ping'}));
        printInfo('[${exchange.value}] Sent ping');
      } catch (e) {
        printError('[${exchange.value}] Error sending ping: $e');
      }
    });
  }

  @override
  void stopPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = null;
  }

  @override
  bool handleControlMessage(dynamic data) {
    if (data is! Map) return false;

    final channel = data['channel'] as String?;

    // Pong response
    if (channel == 'pong') {
      printInfo('[${exchange.value}] Pong received');
      return true;
    }
    // Subscription confirmation: rs.sub.kline.BTC_USDT
    if (channel != null && channel.startsWith('rs.')) {
      printInfo('[${exchange.value}] Subscription confirmed: $channel');
      return true;
    }
    // Error
    if (channel == 'rs.error') {
      printError('[${exchange.value}] Server error: ${data['data']}');
      return true;
    }

    return false;
  }

  @override
  bool isCandlestickUpdate(dynamic data) {
    return data is Map &&
        data['channel'] == 'push.kline' &&
        data['data'] != null;
  }

  @override
  CandlestickData? parseCandlestickData(dynamic message) {
    if (!isCandlestickUpdate(message)) return null;

    final kline = message['data'] as Map<String, dynamic>;
    printInfo('[${exchange.value}] Kline close=${kline['c']}');

    return CandlestickData(
      // 't' is a seconds timestamp
      timestamp: DateTime.fromMillisecondsSinceEpoch(
          (_parseNum(kline['t']) * 1000).toInt()),
      open: _parseDouble(kline['o']),
      high: _parseDouble(kline['h']),
      low: _parseDouble(kline['l']),
      close: _parseDouble(kline['c']),
      volume: _parseDouble(kline['a'] ?? kline['q'] ?? 0),
    );
  }

  static num _parseNum(dynamic v) {
    if (v is num) return v;
    return num.parse(v.toString());
  }

  static double _parseDouble(dynamic v) {
    if (v is num) return v.toDouble();
    return double.parse(v.toString());
  }

  @override
  void connect(String symbol, {String interval = '1'}) {
    if (_isConnecting) return;
    _isConnecting = true;
    super.connect(symbol, interval: interval);
    _isConnecting = false;
  }

  @override
  void disconnect() {
    _reconnectTimer?.cancel();
    super.disconnect();
  }

  @override
  void handleConnectionError() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      if (currentSymbol != null && currentInterval != null && !_isConnecting) {
        printInfo('[${exchange.value}] Reconnecting for $currentSymbol');
        _isConnecting = true;
        connect(currentSymbol!, interval: currentInterval!);
        _isConnecting = false;
      }
    });
  }
}
