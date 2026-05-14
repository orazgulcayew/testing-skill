import 'package:coinalarm/exchanges/core/models/exchange_info.dart';

/// Registry of supported exchanges and their information
class ExchangeRegistry {
  static final Map<Exchange, ExchangeInfo> _exchanges = {
    Exchange.binance: const ExchangeInfo(
      id: 'binance',
      displayName: 'Binance',
      svgIconPathLight: 'assets/icons/binance-text.svg',
      svgIconPathDark: 'assets/icons/binance-text.svg',
      shapeLogoPath: 'assets/icons/binance.svg',
      supportedCategories: [
        MarketCategory.spot,
        MarketCategory.futures,
      ],
    ),
    Exchange.bybit: const ExchangeInfo(
      id: 'bybit',
      displayName: 'Bybit',
      svgIconPathLight: 'assets/icons/bybit_light.svg',
      svgIconPathDark: 'assets/icons/bybit.svg',
      shapeLogoPath: 'assets/icons/bybit.svg',
      supportedCategories: [
        MarketCategory.spot,
        MarketCategory.futures,
      ],
    ),
    Exchange.okx: const ExchangeInfo(
      id: 'okx',
      displayName: 'OKX',
      svgIconPathLight: 'assets/icons/okx_light.svg',
      svgIconPathDark: 'assets/icons/okx.svg',
      shapeLogoPath: 'assets/icons/okx.svg',
      supportedCategories: [
        MarketCategory.spot,
        MarketCategory.futures,
      ],
    ),
    Exchange.mexc: const ExchangeInfo(
      id: 'mexc',
      displayName: 'MEXC',
      svgIconPathLight: 'assets/icons/mexc_light.svg',
      svgIconPathDark: 'assets/icons/mexc.svg',
      shapeLogoPath: 'assets/icons/mexc.svg',
      supportedCategories: [
        MarketCategory.spot,
        MarketCategory.futures,
      ],
    ),
    Exchange.upbit: const ExchangeInfo(
      id: 'upbit',
      displayName: 'Upbit',
      svgIconPathLight: 'assets/icons/upbit.svg',
      svgIconPathDark: 'assets/icons/upbit.svg',
      shapeLogoPath: 'assets/icons/upbit.svg',
      supportedCategories: [
        MarketCategory.spot,
      ],
    ),
  };

  /// Get the ExchangeInfo for a specific exchange
  static ExchangeInfo getExchangeInfo(Exchange exchange) {
    return _exchanges[exchange]!;
  }

  /// Get all supported exchanges
  static List<Exchange> get supportedExchanges => _exchanges.keys.toList();

  /// Check if an exchange is supported
  static bool isSupported(String exchangeId) {
    try {
      Exchange.fromString(exchangeId);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Get the Exchange enum for a given exchange ID
  static Exchange getExchange(String exchangeId) {
    return Exchange.fromString(exchangeId);
  }
}
