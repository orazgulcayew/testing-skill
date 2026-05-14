import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:coinalarm/config/utils/log_helpers.dart';
import 'package:coinalarm/exchanges/core/models/exchange_info.dart';
import 'package:coinalarm/exchanges/core/websocket/exchange_websocket_service.dart';
import 'package:coinalarm/exchanges/mexc/mexc_interval_adapter.dart';
import 'package:coinalarm/features/chart/data/models/candlestick.dart';
import 'package:protobuf/protobuf.dart';

/// MEXC spot kline WebSocket service.
/// The spot endpoint pushes binary protobuf frames encoded as
/// PushDataV3ApiWrapper (field 308 = PublicSpotKlineV3Api).
class MexcSpotWebSocketService extends BaseWebSocketService {
  Timer? _pingTimer;
  Timer? _reconnectTimer;
  bool _isConnecting = false;
  final MexcIntervalAdapter _intervalAdapter = MexcIntervalAdapter();

  @override
  Exchange get exchange => Exchange.mexc;

  @override
  MarketCategory get marketCategory => MarketCategory.spot;

  @override
  String get baseWsUrl => 'wss://wbs-api.mexc.com/ws';

  @override
  String getWebSocketUrl(String symbol, String interval) => baseWsUrl;

  @override
  dynamic getSubscriptionMessage(String symbol, String interval) {
    final mexcInterval = _intervalAdapter.toExchangeValue(interval);
    return {
      'method': 'SUBSCRIPTION',
      'params': [
        'spot@public.kline.v3.api.pb@${symbol.toUpperCase()}@$mexcInterval'
      ],
    };
  }

  @override
  void startPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      try {
        channel?.sink.add(jsonEncode({'method': 'PING'}));
        printInfo('[${exchange.value}] Sent PING');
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
  bool handleControlMessage(dynamic data) {
    if (data is Map) {
      // Subscription ack: { code: 0, msg: "spot@public.kline.v3.api.pb@..." }
      if (data['code'] != null && data['channel'] == null) {
        printInfo('[${exchange.value}] Subscription ack: ${data['msg']}');
        return true;
      }
      if (data['msg'] == 'PONG') {
        printInfo('[${exchange.value}] Pong received');
        return true;
      }
    }
    return false;
  }

  @override
  void handleBinaryMessage(Uint8List bytes) {
    try {
      final kline = _decodeKlineWrapper(bytes);
      if (kline == null) return;

      printInfo('[${exchange.value}] Kline close=${kline.closingPrice}');
      emitCandle(CandlestickData(
        timestamp:
            DateTime.fromMillisecondsSinceEpoch(kline.windowStart * 1000),
        open: double.parse(kline.openingPrice),
        high: double.parse(kline.highestPrice),
        low: double.parse(kline.lowestPrice),
        close: double.parse(kline.closingPrice),
        volume: kline.volume.isEmpty ? 0.0 : double.parse(kline.volume),
      ));
    } catch (e) {
      printError('[${exchange.value}] Error decoding protobuf frame: $e');
    }
  }

  @override
  bool isCandlestickUpdate(dynamic data) => false;

  @override
  CandlestickData? parseCandlestickData(dynamic message) => null;

  // ── Protobuf decoding ──────────────────────────────────────────────────────

  /// Decode `PushDataV3ApiWrapper` and extract `publicSpotKline` (field 308).
  _SpotKlineFields? _decodeKlineWrapper(Uint8List bytes) {
    final reader = CodedBufferReader(bytes);
    List<int>? klineBytes;

    while (!reader.isAtEnd()) {
      final tag = reader.readTag();
      final fieldNumber = tag >> 3;
      if (fieldNumber == 308) {
        klineBytes = reader.readBytes();
      } else {
        reader.skipField(tag);
      }
    }
    if (klineBytes == null) return null;
    return _decodeSpotKline(klineBytes);
  }

  /// Decode `PublicSpotKlineV3Api` fields.
  _SpotKlineFields? _decodeSpotKline(List<int> bytes) {
    final kr = CodedBufferReader(bytes);
    String interval = '';
    int windowStart = 0;
    String openingPrice = '';
    String closingPrice = '';
    String highestPrice = '';
    String lowestPrice = '';
    String volume = '';

    while (!kr.isAtEnd()) {
      final tag = kr.readTag();
      final fieldNumber = tag >> 3;

      switch (fieldNumber) {
        case 1:
          interval = kr.readString();
        case 2:
          windowStart = kr.readInt64().toInt();
        case 3:
          openingPrice = kr.readString();
        case 4:
          closingPrice = kr.readString();
        case 5:
          highestPrice = kr.readString();
        case 6:
          lowestPrice = kr.readString();
        case 7:
          volume = kr.readString();
        default:
          kr.skipField(tag);
      }
    }

    if (closingPrice.isEmpty) return null;
    return _SpotKlineFields(
      interval: interval,
      windowStart: windowStart,
      openingPrice: openingPrice,
      closingPrice: closingPrice,
      highestPrice: highestPrice,
      lowestPrice: lowestPrice,
      volume: volume,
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

class _SpotKlineFields {
  final String interval;
  final int windowStart;
  final String openingPrice;
  final String closingPrice;
  final String highestPrice;
  final String lowestPrice;
  final String volume;

  const _SpotKlineFields({
    required this.interval,
    required this.windowStart,
    required this.openingPrice,
    required this.closingPrice,
    required this.highestPrice,
    required this.lowestPrice,
    required this.volume,
  });
}
