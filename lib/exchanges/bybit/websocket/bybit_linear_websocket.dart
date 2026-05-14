import 'dart:async';
import 'dart:convert';

import 'package:coinalarm/config/utils/log_helpers.dart';
import 'package:coinalarm/exchanges/core/models/exchange_info.dart';
import 'package:coinalarm/exchanges/core/websocket/exchange_websocket_service.dart';
import 'package:coinalarm/features/chart/data/models/candlestick.dart';

/// Bybit Linear (USDT Perpetual) WebSocket service implementation
class BybitLinearWebSocketService extends BaseWebSocketService {
  Timer? _pingTimer;
  Timer? _reconnectTimer;
  bool _isConnecting = false;

  @override
  Exchange get exchange => Exchange.bybit;

  @override
  MarketCategory get marketCategory => MarketCategory.futures;

  @override
  String get baseWsUrl => 'wss://stream.bybit.com/v5/public/linear';

  @override
  String getWebSocketUrl(String symbol, String interval) {
    return baseWsUrl;
  }

  @override
  dynamic getSubscriptionMessage(String symbol, String interval) {
    final formattedSymbol = symbol.toUpperCase();
    return {
      'op': 'subscribe',
      'args': ['kline.$interval.$formattedSymbol'],
    };
  }

  @override
  void startPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 20), (timer) {
      try {
        printInfo('[${exchange.value}] Sending ping');
        if (channel != null) {
          channel!.sink.add(jsonEncode({'op': 'ping'}));
        }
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
    if (data['success'] == true && data['ret_msg'] == 'OK') {
      printInfo('[${exchange.value}] Connection successful');
      return true;
    }

    if (data['op'] == 'pong') {
      printInfo('[${exchange.value}] Pong received');
      return true;
    }

    if (data['success'] == false) {
      printError('[${exchange.value}] Subscription error: ${data['ret_msg']}');
      return true;
    }

    return false;
  }

  @override
  bool isCandlestickUpdate(dynamic data) {
    return data is Map &&
        data['topic']?.toString().startsWith('kline.') == true &&
        data['data'] != null &&
        data['data'].isNotEmpty;
  }

  @override
  CandlestickData? parseCandlestickData(dynamic message) {
    if (!isCandlestickUpdate(message)) return null;

    final kline = message['data'][0];
    printInfo(
        '[${exchange.value}] Processing kline for $currentSymbol: ${kline['close']}');

    return CandlestickData(
      timestamp: DateTime.fromMillisecondsSinceEpoch(kline['start']),
      open: parseNumber(kline['open']),
      high: parseNumber(kline['high']),
      low: parseNumber(kline['low']),
      close: parseNumber(kline['close']),
      volume: parseNumber(kline['volume']),
    );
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
}
