import 'package:coinalarm/exchanges/binance/binance_interval_adapter.dart';
import 'package:coinalarm/exchanges/core/adapters/exchange_interval_adapter.dart';
import 'package:coinalarm/exchanges/core/models/exchange_info.dart';
import 'package:coinalarm/exchanges/exchange_service.dart';
import 'package:coinalarm/features/chart/data/models/candlestick.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';

/// Implementation of the Binance Futures exchange service
class BinanceFuturesService extends ExchangeService {
  final Dio _dio = Dio();
  final BinanceIntervalAdapter _intervalAdapter = BinanceIntervalAdapter();

  @override
  Exchange get exchange => Exchange.binance;

  @override
  MarketCategory get marketCategory => MarketCategory.futures;

  @override
  String get baseUrl => 'https://fapi.binance.com';

  @override
  ExchangeIntervalAdapter get intervalAdapter => _intervalAdapter;

  @override
  Dio get client => _dio;

  @override
  void configureClient() {
    super.configureClient();
    _dio.options.baseUrl = baseUrl;

    // Add logging for development if needed
    // _dio.interceptors.add(PrettyDioLogger(
    //   requestHeader: true,
    //   requestBody: true,
    //   responseHeader: true,
    //   responseBody: true,
    //   compact: true,
    // ));
  }

  @override
  Future<List<CandlestickData>> getKlines({
    required String symbol,
    required String interval,
    int? limit,
    int? endTime,
  }) async {
    try {
      // Convert interval to Binance format
      final binanceInterval = convertIntervalToExchangeFormat(interval);

      final response = await client.get(
        '/fapi/v1/klines',
        queryParameters: {
          'symbol': symbol,
          'interval': binanceInterval,
          if (limit != null) 'limit': limit,
          if (endTime != null) 'endTime': endTime,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> klines = response.data;
        // Binance returns candles in reverse chronological order (newest first)
        // For consistency with other exchanges and to work properly with loadMore,
        // we need to reverse the order to have oldest first
        final candles = klines
            .map((kline) => CandlestickData.fromJson(kline, exchange: exchange))
            .toList();
        return candles.reversed.toList();
      }

      throw Exception('${'exchange.errors.failedToFetchKlines'.tr()}: ${response.statusCode}');
    } on DioException catch (e) {
      throw handleDioError(e);
    } catch (e) {
      throw Exception('exchange.errors.failedToFetchKlinesWithError'.tr(namedArgs: {'error': e.toString()}));
    }
  }

  @override
  List<String> getSupportedIntervals() {
    return BinanceIntervalAdapter.getSupportedIntervals();
  }
}
