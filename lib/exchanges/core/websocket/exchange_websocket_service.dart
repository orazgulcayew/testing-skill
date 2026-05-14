import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:coinalarm/config/utils/log_helpers.dart';
import 'package:coinalarm/exchanges/core/models/exchange_info.dart';
import 'package:coinalarm/features/chart/data/models/candlestick.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Base abstract class for all exchange WebSocket services
abstract class ExchangeWebSocketService {
  /// The exchange this WebSocket service is for
  Exchange get exchange;

  /// The market category this WebSocket service is for
  MarketCategory get marketCategory;

  /// The base WebSocket URL for the exchange
  String get baseWsUrl;

  /// The current symbol being subscribed to
  String? get currentSymbol;

  /// The current interval being subscribed to
  String? get currentInterval;

  /// Whether the WebSocket connection is active
  bool get isActive;

  /// Stream of candlestick data
  Stream<CandlestickData> get candleStream;

  /// Connect to the WebSocket
  void connect(String symbol, {String interval = '1'});

  /// Disconnect from the WebSocket
  void disconnect();

  /// Pause processing of WebSocket messages
  void pause();

  /// Resume processing of WebSocket messages
  void resume();

  /// Dispose of resources
  void dispose();
}

/// Base implementation of ExchangeWebSocketService with common functionality
abstract class BaseWebSocketService implements ExchangeWebSocketService {
  WebSocketChannel? channel;
  final _candleController = StreamController<CandlestickData>.broadcast();
  StreamSubscription? _subscription;
  bool _isActive = false;
  String? _currentSymbol;
  String? _currentInterval;

  @override
  Stream<CandlestickData> get candleStream => _candleController.stream;

  /// Emit a candle directly to the stream. Intended for subclasses that
  /// parse candles outside the standard text/JSON path (e.g. binary frames).
  void emitCandle(CandlestickData candle) {
    if (_isActive && !_candleController.isClosed) {
      _candleController.add(candle);
    }
  }

  @override
  String? get currentSymbol => _currentSymbol;

  @override
  String? get currentInterval => _currentInterval;

  @override
  bool get isActive => _isActive;

  /// Get the WebSocket URL for the given symbol and interval
  String getWebSocketUrl(String symbol, String interval);

  /// Get the subscription message for the given symbol and interval
  dynamic getSubscriptionMessage(String symbol, String interval) => null;

  /// Parse a WebSocket message into a CandlestickData object
  CandlestickData? parseCandlestickData(dynamic message);

  /// Check if the message is a valid candlestick update
  bool isCandlestickUpdate(dynamic message);

  /// Helper method to parse numbers from various formats
  double parseNumber(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.parse(value);
    throw FormatException('Invalid number format: $value');
  }

  @override
  void connect(String symbol, {String interval = '1'}) {
    // Skip if already connected to the same symbol and interval
    if (channel != null) {
      if (_currentSymbol == symbol && _currentInterval == interval) {
        resume();
        return;
      }
      disconnect();
    }

    _currentSymbol = symbol;
    _currentInterval = interval;
    _isActive = true;

    try {
      // Connect to WebSocket
      final wsUrl = getWebSocketUrl(symbol, interval);
      channel = WebSocketChannel.connect(Uri.parse(wsUrl));

      // Send subscription message if needed
      final subscriptionMessage = getSubscriptionMessage(symbol, interval);
      if (subscriptionMessage != null) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (channel != null) {
            channel!.sink.add(jsonEncode(subscriptionMessage));
          }
        });
      }

      // Listen for messages
      _subscription = channel!.stream.listen(
        _handleMessage,
        onError: _handleError,
        onDone: _handleDone,
        cancelOnError: false,
      );

      // Start ping timer if needed
      startPingTimer();
    } catch (e) {
      printError('[${exchange.value}] Error connecting to WebSocket: $e');
      handleConnectionError();
    }
  }

  /// Handle incoming WebSocket messages
  void _handleMessage(dynamic message) {
    if (!_isActive || _candleController.isClosed) return;

    // Binary frames (e.g. MEXC spot protobuf) — delegate to subclass hook.
    if (message is List<int>) {
      handleBinaryMessage(Uint8List.fromList(message));
      return;
    }
    if (message is Uint8List) {
      handleBinaryMessage(message);
      return;
    }

    // Allow subclasses to intercept raw text messages before JSON decode
    // (e.g. OKX sends plain-text "ping" for keepalive)
    if (handleRawMessage(message)) return;

    try {
      final data = jsonDecode(message);

      // Handle ping/pong and other control messages
      if (handleControlMessage(data)) return;

      // Check if this is a candlestick update
      if (isCandlestickUpdate(data)) {
        final candle = parseCandlestickData(data);
        if (candle != null) {
          _candleController.add(candle);
        }
      }
    } catch (e) {
      printError('[${exchange.value}] Error processing message: $e');
    }
  }

  /// Handle raw (pre-JSON-decode) messages. Return true if the message was
  /// fully handled and no further processing is needed.
  bool handleRawMessage(dynamic message) => false;

  /// Handle binary WebSocket frames. Called when the incoming message is a
  /// [Uint8List] (e.g. protobuf-encoded data from MEXC spot).
  void handleBinaryMessage(Uint8List bytes) {}

  /// Handle control messages like ping/pong, connection status, etc.
  /// Return true if the message was handled, false otherwise
  bool handleControlMessage(dynamic data) => false;

  /// Handle WebSocket errors
  void _handleError(dynamic error, [StackTrace? stackTrace]) {
    printError('[${exchange.value}] WebSocket error: $error');
    if (stackTrace != null) {
      printError('[${exchange.value}] Stack trace: $stackTrace');
    }
    handleConnectionError();
  }

  /// Handle WebSocket connection closure
  void _handleDone() {
    printInfo('[${exchange.value}] WebSocket connection closed');
    handleConnectionError();
  }

  /// Handle connection errors and attempt to reconnect
  void handleConnectionError() {
    // Implement reconnection logic in subclasses
  }

  /// Start a ping timer if needed by the exchange
  void startPingTimer() {
    // Implement in subclasses if needed
  }

  /// Stop the ping timer
  void stopPingTimer() {
    // Implement in subclasses if needed
  }

  @override
  void disconnect() {
    printInfo('[${exchange.value}] Disconnecting WebSocket...');
    _isActive = false;
    _currentSymbol = null;
    _currentInterval = null;
    _subscription?.cancel();
    _subscription = null;
    try {
      channel?.sink.close();
    } catch (e) {
      printError('[${exchange.value}] Error closing WebSocket: $e');
    }
    channel = null;
    stopPingTimer();
  }

  @override
  void pause() {
    printInfo('[${exchange.value}] Pausing WebSocket processing...');
    _isActive = false;
  }

  @override
  void resume() {
    printInfo('[${exchange.value}] Resuming WebSocket processing...');
    if (channel != null && _currentSymbol != null) {
      _isActive = true;
    } else if (_currentSymbol != null) {
      connect(_currentSymbol!, interval: _currentInterval ?? '1');
    }
  }

  @override
  void dispose() {
    disconnect();
    if (!_candleController.isClosed) {
      _candleController.close();
    }
  }
}
