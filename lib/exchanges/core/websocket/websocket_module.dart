import 'package:coinalarm/exchanges/binance/websocket/binance_futures_websocket.dart';
import 'package:coinalarm/exchanges/binance/websocket/binance_spot_websocket.dart';
import 'package:coinalarm/exchanges/bybit/websocket/bybit_linear_websocket.dart';
import 'package:coinalarm/exchanges/bybit/websocket/bybit_spot_websocket.dart';
import 'package:coinalarm/exchanges/core/models/exchange_info.dart';
import 'package:coinalarm/exchanges/core/websocket/exchange_websocket_service.dart';
import 'package:coinalarm/exchanges/mexc/websocket/mexc_futures_websocket.dart';
import 'package:coinalarm/exchanges/mexc/websocket/mexc_spot_websocket.dart';
import 'package:coinalarm/exchanges/okx/websocket/okx_futures_websocket.dart';
import 'package:coinalarm/exchanges/okx/websocket/okx_spot_websocket.dart';
import 'package:coinalarm/exchanges/upbit/websocket/upbit_spot_websocket.dart';
import 'package:get_it/get_it.dart';

/// Module for registering all WebSocket services
class WebSocketModule {
  /// Register all WebSocket services with the service locator
  static void register(GetIt getIt) {
    // Register Binance WebSocket services
    getIt.registerFactory<ExchangeWebSocketService>(
      () => BinanceSpotWebSocketService(),
      instanceName: _getServiceName(Exchange.binance, MarketCategory.spot),
    );

    getIt.registerFactory<ExchangeWebSocketService>(
      () => BinanceFuturesWebSocketService(),
      instanceName: _getServiceName(Exchange.binance, MarketCategory.futures),
    );

    // Register Bybit WebSocket services
    getIt.registerFactory<ExchangeWebSocketService>(
      () => BybitSpotWebSocketService(),
      instanceName: _getServiceName(Exchange.bybit, MarketCategory.spot),
    );

    getIt.registerFactory<ExchangeWebSocketService>(
      () => BybitLinearWebSocketService(),
      instanceName: _getServiceName(Exchange.bybit, MarketCategory.futures),
    );

    // Register OKX WebSocket services
    getIt.registerFactory<ExchangeWebSocketService>(
      () => OkxSpotWebSocketService(),
      instanceName: _getServiceName(Exchange.okx, MarketCategory.spot),
    );

    getIt.registerFactory<ExchangeWebSocketService>(
      () => OkxFuturesWebSocketService(),
      instanceName: _getServiceName(Exchange.okx, MarketCategory.futures),
    );

    // Register MEXC WebSocket services
    getIt.registerFactory<ExchangeWebSocketService>(
      () => MexcSpotWebSocketService(),
      instanceName: _getServiceName(Exchange.mexc, MarketCategory.spot),
    );

    getIt.registerFactory<ExchangeWebSocketService>(
      () => MexcFuturesWebSocketService(),
      instanceName: _getServiceName(Exchange.mexc, MarketCategory.futures),
    );

    // Register Upbit WebSocket services (spot only)
    getIt.registerFactory<ExchangeWebSocketService>(
      () => UpbitSpotWebSocketService(),
      instanceName: _getServiceName(Exchange.upbit, MarketCategory.spot),
    );
  }

  /// Get the appropriate WebSocket service for a given exchange and market category
  static ExchangeWebSocketService getWebSocketService(
    GetIt getIt,
    Exchange exchange,
    MarketCategory category,
  ) {
    final instanceName = _getServiceName(exchange, category);

    try {
      return getIt<ExchangeWebSocketService>(instanceName: instanceName);
    } catch (e) {
      throw Exception('WebSocket service not found: $instanceName');
    }
  }

  /// Get the appropriate WebSocket service using string identifiers
  static ExchangeWebSocketService getWebSocketServiceByName(
    GetIt getIt,
    String exchangeName,
    String categoryName,
  ) {
    try {
      final exchange = Exchange.fromString(exchangeName);
      final category = MarketCategory.fromString(categoryName);
      return getWebSocketService(getIt, exchange, category);
    } catch (e) {
      throw Exception(
          'WebSocket service not found: $exchangeName/$categoryName');
    }
  }

  /// Generate a unique service name for a given exchange and market category
  static String _getServiceName(Exchange exchange, MarketCategory category) {
    return 'websocket_${exchange.value}_${category.value}';
  }
}
