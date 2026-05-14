import 'package:coinalarm/exchanges/core/adapters/exchange_interval_adapter.dart';
import 'package:coinalarm/exchanges/core/models/chart_interval.dart';
import 'package:coinalarm/exchanges/core/models/exchange_info.dart';
import 'package:coinalarm/features/chart/data/models/candlestick.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';

/// Base abstract class for all exchange services
abstract class ExchangeService {
  /// The exchange this service is for
  Exchange get exchange;

  /// The market category this service is for
  MarketCategory get marketCategory;

  /// The base URL for the exchange API
  String get baseUrl;

  /// The Dio HTTP client for making API requests
  Dio get client;

  /// Get the interval adapter for this exchange
  ExchangeIntervalAdapter get intervalAdapter;

  /// Initialize the exchange service
  ExchangeService init() {
    _registerAdapter();
    configureClient();
    return this;
  }

  /// Configure the HTTP client with exchange-specific settings
  void configureClient() {
    // Default implementation
    client.options.baseUrl = baseUrl;
  }

  /// Register the exchange's interval adapter
  void _registerAdapter() {
    ChartIntervalRegistry.registerAdapter(exchange, intervalAdapter);
  }

  /// Max candles per page this exchange API supports.
  /// Used by the repository so chart_bloc can determine hasReachedEnd correctly.
  int get klinePageSize => 500;

  /// Get candlestick data for a trading pair
  Future<List<CandlestickData>> getKlines({
    required String symbol,
    required String interval,
    int? limit,
    int? endTime,
  });

  /// Convert a standard interval key to an exchange-specific API value
  String convertIntervalToExchangeFormat(String intervalKey) {
    return intervalAdapter.toExchangeValue(intervalKey);
  }

  /// Convert an exchange-specific API value to a standard interval key
  String convertExchangeFormatToInterval(String apiValue) {
    return intervalAdapter.fromExchangeValue(apiValue);
  }

  /// Get a ChartInterval object from an exchange-specific API value
  ChartInterval? getChartIntervalFromExchangeValue(String apiValue) {
    final standardKey = convertExchangeFormatToInterval(apiValue);
    return ChartInterval.fromKey(standardKey);
  }

  /// Check if the exchange supports a specific interval
  bool supportsInterval(String intervalKey) {
    return getSupportedIntervals().contains(intervalKey);
  }

  /// Get all interval keys supported by this exchange
  List<String> getSupportedIntervals();

  /// Get the default interval key for this exchange
  String getDefaultIntervalKey() => '60'; // 1 hour by default

  /// Handle Dio errors with proper error message extraction
  /// Avoids duplicating error handling in each exchange service implementation
  DioException handleDioError(DioException error) {
    if (error.response == null) {
      return DioException(
        requestOptions: error.requestOptions,
        error: 'exchange.errors.networkError'.tr(),
      );
    }

    final responseData = error.response?.data;

    if (responseData is Map<String, dynamic>) {
      final message = responseData['message'] as String? ??
          responseData['msg'] as String? ??
          responseData['error'] as String? ??
          'exchange.errors.unknownError'.tr();

      return DioException(
        requestOptions: error.requestOptions,
        response: error.response,
        error: message,
      );
    } else if (responseData is String) {
      return DioException(
        requestOptions: error.requestOptions,
        response: error.response,
        error: responseData,
      );
    }

    return DioException(
      requestOptions: error.requestOptions,
      response: error.response,
      error: error.message ?? 'exchange.errors.unknownError'.tr(),
    );
  }
}
