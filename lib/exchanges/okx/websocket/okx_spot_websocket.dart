import 'dart:async';

import 'package:coinalarm/config/utils/log_helpers.dart';
import 'package:coinalarm/exchanges/core/models/exchange_info.dart';
import 'package:coinalarm/exchanges/core/websocket/exchange_websocket_service.dart';
import 'package:coinalarm/exchanges/okx/okx_interval_adapter.dart';
import 'package:coinalarm/features/chart/data/models/candlestick.dart';

class OkxSpotWebSocketService extends BaseWebSocketService {
  Timer? _pingTimer;
  Timer? _reconnectTimer;
  bool _isConnecting = false;
  final OkxIntervalAdapter _intervalAdapter = OkxIntervalAdapter();

  @override
  Exchange get exchange => Exchange.okx;

  @override
  MarketCategory get marketCategory => MarketCategory.spot;

  @override
  String get baseWsUrl => 'wss://ws.okx.com:8443/ws/v5/business';

  @override
  String getWebSocketUrl(String symbol, String interval) => baseWsUrl;

  @override
  dynamic getSubscriptionMessage(String symbol, String interval) {
    final okxBar = _intervalAdapter.toExchangeValue(interval);
    return {
      'op': 'subscribe',
      'args': [
        {'channel': 'candle$okxBar', 'instId': symbol},
      ],
    };
  }

  @override
  void startPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 20), (timer) {
      try {
        printInfo('[${exchange.value}] Sending ping');
        channel?.sink.add('ping');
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
  bool handleRawMessage(dynamic message) {
    if (message == 'ping') {
      channel?.sink.add('pong');
      printInfo('[${exchange.value}] Responded pong to server ping');
      return true;
    }
    if (message == 'pong') return true;
    return false;
  }

  @override
  bool handleControlMessage(dynamic data) {
    if (data['event'] == 'subscribe') {
      printInfo('[${exchange.value}] Subscription confirmed: ${data['arg']}');
      return true;
    }
    if (data['event'] == 'error') {
      printError('[${exchange.value}] Subscription error: ${data['msg']}');
      return true;
    }
    return false;
  }

  @override
  bool isCandlestickUpdate(dynamic data) {
    return data is Map &&
        data['arg']?['channel']?.toString().startsWith('candle') == true &&
        data['data'] != null &&
        (data['data'] as List).isNotEmpty;
  }

  @override
  CandlestickData? parseCandlestickData(dynamic message) {
    if (!isCandlestickUpdate(message)) return null;

    final kline = message['data'][0] as List<dynamic>;
    printInfo('[${exchange.value}] Processing kline for $currentSymbol: ${kline[4]}');

    return CandlestickData(
      timestamp: DateTime.fromMillisecondsSinceEpoch(int.parse(kline[0])),
      open: double.parse(kline[1]),
      high: double.parse(kline[2]),
      low: double.parse(kline[3]),
      close: double.parse(kline[4]),
      volume: double.parse(kline[5]),
    );
  }

  /// OKX sends plain-text "ping" — must respond before JSON decode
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
        printInfo('[${exchange.value}] Attempting to reconnect for symbol: $currentSymbol');
        _isConnecting = true;
        connect(currentSymbol!, interval: currentInterval!);
        _isConnecting = false;
      }
    });
  }
}
