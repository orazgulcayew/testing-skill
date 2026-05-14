import 'dart:async';

import 'package:coinalarm/config/utils/log_helpers.dart';
import 'package:coinalarm/exchanges/core/models/exchange_info.dart';
import 'package:coinalarm/exchanges/core/websocket/exchange_websocket_service.dart';
import 'package:coinalarm/features/chart/data/models/candlestick.dart';

/// Binance Futures WebSocket service implementation
class BinanceFuturesWebSocketService extends BaseWebSocketService {
  Timer? _reconnectTimer;
  bool _isConnecting = false;

  @override
  Exchange get exchange => Exchange.binance;

  @override
  MarketCategory get marketCategory => MarketCategory.futures;

  @override
  String get baseWsUrl => 'wss://fstream.binance.com/market/ws';

  @override
  String getWebSocketUrl(String symbol, String interval) {
    return '$baseWsUrl/${symbol.toLowerCase()}@kline_$interval';
  }

  @override
  bool isCandlestickUpdate(dynamic data) {
    return data is Map && data['e'] == 'kline';
  }

  @override
  CandlestickData? parseCandlestickData(dynamic message) {
    if (message is! Map || message['e'] != 'kline') return null;

    final kline = message['k'];
    printInfo(
        '[${exchange.value}] Processing kline for $currentSymbol: ${kline['c']}');

    return CandlestickData(
      timestamp: DateTime.fromMillisecondsSinceEpoch(kline['t']),
      open: parseNumber(kline['o']),
      high: parseNumber(kline['h']),
      low: parseNumber(kline['l']),
      close: parseNumber(kline['c']),
      volume: parseNumber(kline['v']),
    );
  }

  @override
  void connect(String symbol, {String interval = '1'}) {
    if (_isConnecting) return;
    _isConnecting = true;

    super.connect(symbol, interval: interval);

    _isConnecting = false;
  }

  @override
  void handleConnectionError() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      if (currentSymbol != null && currentInterval != null && !_isConnecting) {
        printInfo(
            '[${exchange.value}] Attempting to reconnect for symbol: $currentSymbol');
        _isConnecting = true;
        connect(currentSymbol!, interval: currentInterval!);
        _isConnecting = false;
      }
    });
  }

  @override
  void disconnect() {
    _reconnectTimer?.cancel();
    super.disconnect();
  }
}
