import 'package:coinalarm/exchanges/exchange_registry.dart';
import 'package:easy_localization/easy_localization.dart';

/// Represents a supported exchange with its metadata
class ExchangeInfo {
  /// Unique identifier for the exchange (lowercase, used in APIs)
  final String id;

  /// Display name for the exchange (proper case for UI)
  final String displayName;

  /// Path to the light theme SVG icon
  final String svgIconPathLight;

  /// Path to the dark theme SVG icon
  final String svgIconPathDark;

  /// Path to the shape logo (used as secondary branding)
  final String? shapeLogoPath;

  /// List of supported market categories (e.g., 'spot', 'futures')
  final List<MarketCategory> supportedCategories;

  /// Whether the exchange supports WebSocket connections
  final bool supportsWebSocket;

  const ExchangeInfo({
    required this.id,
    required this.displayName,
    required this.svgIconPathLight,
    required this.svgIconPathDark,
    this.shapeLogoPath,
    required this.supportedCategories,
    this.supportsWebSocket = true,
  });
}

/// Enum for supported market categories
enum MarketCategory {
  spot,
  futures;

  /// Get the string representation of the market category
  String get value {
    switch (this) {
      case MarketCategory.spot:
        return 'spot';
      case MarketCategory.futures:
        return 'futures';
    }
  }

  /// Create a MarketCategory from a string
  static MarketCategory fromString(String value) {
    switch (value.toLowerCase()) {
      case 'spot':
        return MarketCategory.spot;
      case 'futures':
        return MarketCategory.futures;
      default:
        throw ArgumentError('exchange.errors.unsupportedMarketCategory'.tr(namedArgs: {'category': value}));
    }
  }
}

/// Enum for supported exchanges
enum Exchange {
  binance,
  bybit,
  okx,
  mexc,
  upbit;

  /// Get the string representation of the exchange
  String get value {
    switch (this) {
      case Exchange.binance:
        return 'binance';
      case Exchange.bybit:
        return 'bybit';
      case Exchange.okx:
        return 'okx';
      case Exchange.mexc:
        return 'mexc';
      case Exchange.upbit:
        return 'upbit';
    }
  }

  /// Get the ExchangeInfo for this exchange
  ExchangeInfo get info => ExchangeRegistry.getExchangeInfo(this);

  /// Create an Exchange from a string
  static Exchange fromString(String value) {
    switch (value.toLowerCase()) {
      case 'binance':
        return Exchange.binance;
      case 'bybit':
        return Exchange.bybit;
      case 'okx':
        return Exchange.okx;
      case 'mexc':
        return Exchange.mexc;
      case 'upbit':
        return Exchange.upbit;
      default:
        throw ArgumentError('exchange.errors.unsupportedExchange'.tr(namedArgs: {'value': value}));
    }
  }
}
