import 'package:coinalarm/exchanges/binance/binance_futures_service.dart';
import 'package:coinalarm/exchanges/binance/binance_spot_service.dart';
import 'package:coinalarm/exchanges/bybit/bybit_linear_service.dart';
import 'package:coinalarm/exchanges/bybit/bybit_spot_service.dart';
import 'package:coinalarm/exchanges/core/models/exchange_info.dart';
import 'package:coinalarm/exchanges/exchange_service.dart';
import 'package:coinalarm/exchanges/mexc/mexc_futures_service.dart';
import 'package:coinalarm/exchanges/mexc/mexc_spot_service.dart';
import 'package:coinalarm/exchanges/okx/okx_futures_service.dart';
import 'package:coinalarm/exchanges/okx/okx_spot_service.dart';
import 'package:coinalarm/exchanges/upbit/upbit_spot_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:get_it/get_it.dart';

/// Module for registering all exchange-related services
class ExchangesModule {
  /// Register all exchange services with the service locator
  static void register(GetIt getIt) {
    // Register Binance services
    getIt.registerSingleton<ExchangeService>(
      BinanceSpotService().init(),
      instanceName: _getServiceName(Exchange.binance, MarketCategory.spot),
    );

    getIt.registerSingleton<ExchangeService>(
      BinanceFuturesService().init(),
      instanceName: _getServiceName(Exchange.binance, MarketCategory.futures),
    );

    // Register Bybit services
    getIt.registerSingleton<ExchangeService>(
      BybitSpotService().init(),
      instanceName: _getServiceName(Exchange.bybit, MarketCategory.spot),
    );

    getIt.registerSingleton<ExchangeService>(
      BybitFuturesService().init(),
      instanceName: _getServiceName(Exchange.bybit, MarketCategory.futures),
    );

    // Register OKX services
    getIt.registerSingleton<ExchangeService>(
      OkxSpotService().init(),
      instanceName: _getServiceName(Exchange.okx, MarketCategory.spot),
    );

    getIt.registerSingleton<ExchangeService>(
      OkxFuturesService().init(),
      instanceName: _getServiceName(Exchange.okx, MarketCategory.futures),
    );

    // Register MEXC services
    getIt.registerSingleton<ExchangeService>(
      MexcSpotService().init(),
      instanceName: _getServiceName(Exchange.mexc, MarketCategory.spot),
    );

    getIt.registerSingleton<ExchangeService>(
      MexcFuturesService().init(),
      instanceName: _getServiceName(Exchange.mexc, MarketCategory.futures),
    );

    // Register Upbit services (spot only)
    getIt.registerSingleton<ExchangeService>(
      UpbitSpotService().init(),
      instanceName: _getServiceName(Exchange.upbit, MarketCategory.spot),
    );
  }

  /// Get the appropriate exchange service for a given exchange and market category
  static ExchangeService getExchangeService(
    GetIt getIt,
    Exchange exchange,
    MarketCategory category,
  ) {
    final instanceName = _getServiceName(exchange, category);

    try {
      return getIt<ExchangeService>(instanceName: instanceName);
    } catch (e) {
      throw Exception('exchange.errors.serviceNotFound'.tr(namedArgs: {'instanceName': instanceName}));
    }
  }

  /// Get the appropriate exchange service using string identifiers
  static ExchangeService getExchangeServiceByName(
    GetIt getIt,
    String exchangeName,
    String categoryName,
  ) {
    try {
      final exchange = Exchange.fromString(exchangeName);
      final category = MarketCategory.fromString(categoryName);
      return getExchangeService(getIt, exchange, category);
    } catch (e) {
      throw Exception(
          'exchange.errors.serviceNotFoundByName'.tr(namedArgs: {'exchangeName': exchangeName, 'categoryName': categoryName}));
    }
  }

  /// Generate a unique service name for a given exchange and market category
  static String _getServiceName(Exchange exchange, MarketCategory category) {
    return '${exchange.value}_${category.value}';
  }

  /// Map a legacy category name to a MarketCategory
  static MarketCategory mapCategoryName(String category) {
    switch (category.toLowerCase()) {
      case 'spot':
        return MarketCategory.spot;
      case 'futures':
        return MarketCategory.futures;
      default:
        throw ArgumentError('exchange.errors.unsupportedMarketCategory'.tr(namedArgs: {'category': category}));
    }
  }
}
