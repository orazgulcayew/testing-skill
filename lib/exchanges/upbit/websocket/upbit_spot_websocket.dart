import 'dart:async';

import 'package:coinalarm/config/utils/log_helpers.dart';
import 'package:coinalarm/exchanges/core/models/exchange_info.dart';
import 'package:coinalarm/exchanges/core/websocket/exchange_websocket_service.dart';
import 'package:coinalarm/features/chart/data/models/candlestick.dart';

class UpbitSpotWebSocketService extends BaseWebSocketService {
  Timer? _pingTimer;
  Timer? _reconnectTimer;
  bool _isConnecting = false;

  // Upbit WebSocket candle interval format differs from the REST path segments
  static const Map<String, String> _wsIntervalMap = {
    '1': '1m',
    '3': '3m',
    '5': '5m',
    '15': '15m',
    '30': '30m',
    '60': '60m',
    '240': '4h',
    'D': '1d',
    'W': '1w',
    'M': '1mo',
  };

  @override
  Exchange get exchange => Exchange.upbit;

  @override
  MarketCategory get marketCategory => MarketCategory.spot;

  @override
  String get baseWsUrl => 'wss://api.upbit.com/websocket/v1';

  @override
  String getWebSocketUrl(String symbol, String interval) => baseWsUrl;

  @override
  dynamic getSubscriptionMessage(String symbol, String interval) {
    final wsUnit = _wsIntervalMap[interval] ?? '1m';
    return [
      {'ticket': 'ticket-${DateTime.now().millisecondsSinceEpoch}'},
      {
        'type': 'candle.$wsUnit',
        'codes': [symbol]
      },
    ];
  }

  @override
  void startPingTimer() {
    _pingTimer?.cancel();
    // Upbit closes idle connections after 120s; send a ping every 20s
    _pingTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      try {
        if (channel != null) {
          channel!.sink.add('PING');
          printInfo('[${exchange.value}] Sent PING');
        }
      } catch (e) {
        printError('[${exchange.value}] Error sending PING: $e');
      }
    });
  }

  @override
  void stopPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = null;
  }

  @override
  bool handleRawMessage(dynamic message) {
    if (message is String && message == 'PONG') {
      printInfo('[${exchange.value}] Received PONG');
      return true;
    }
    return false;
  }

  @override
  bool isCandlestickUpdate(dynamic data) {
    return data is Map &&
        (data['type'] as String?)?.startsWith('candle.') == true;
  }

  @override
  CandlestickData? parseCandlestickData(dynamic message) {
    if (!isCandlestickUpdate(message)) return null;

    try {
      printInfo(
          '[${exchange.value}] Processing candle for $currentSymbol: ${message['trade_price']}');

      return CandlestickData(
        timestamp: CandlestickData.upbitTimestampFromMap(
            Map<String, dynamic>.from(message as Map)),
        open: _parseNum(message['opening_price']),
        high: _parseNum(message['high_price']),
        low: _parseNum(message['low_price']),
        close: _parseNum(message['trade_price']),
        volume: _parseNum(message['candle_acc_trade_volume']),
      );
    } catch (e) {
      printError('[${exchange.value}] Error parsing candle: $e');
      return null;
    }
  }

  double _parseNum(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.parse(value);
    throw FormatException('Invalid number: $value');
  }

  @override
  void handleConnectionError() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      if (currentSymbol != null && currentInterval != null && !_isConnecting) {
        printInfo(
            '[${exchange.value}] Attempting to reconnect for $currentSymbol');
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
