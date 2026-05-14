import 'package:coinalarm/core/api/api_client.dart';
import 'package:coinalarm/exchanges/core/adapters/exchange_interval_adapter.dart';
import 'package:coinalarm/exchanges/core/models/exchange_info.dart';
import 'package:coinalarm/exchanges/exchange_service.dart';
import 'package:coinalarm/exchanges/mexc/mexc_interval_adapter.dart';
import 'package:coinalarm/features/chart/data/models/candlestick.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';

class MexcSpotService extends ExchangeService {
  final Dio _dio = Dio();
  final MexcIntervalAdapter _intervalAdapter = MexcIntervalAdapter();

  @override
  Exchange get exchange => Exchange.mexc;

  @override
  MarketCategory get marketCategory => MarketCategory.spot;

  @override
  String get baseUrl => 'https://api.mexc.com';

  @override
  ExchangeIntervalAdapter get intervalAdapter => _intervalAdapter;

  @override
  Dio get client => _dio;

  @override
  int get klinePageSize => 500;

  @override
  void configureClient() {
    super.configureClient();
    _dio.options.baseUrl = kIsWeb
        ? '${ApiClient.exchangeWebProxyBaseUrl}/mexc'
        : baseUrl;
  }

  @override
  Future<List<CandlestickData>> getKlines({
    required String symbol,
    required String interval,
    int? limit,
    int? endTime,
  }) async {
    try {
      final mexcInterval = convertIntervalToExchangeFormat(interval);
      final restInterval = MexcIntervalAdapter.toSpotRestValue(mexcInterval);

      final queryParameters = <String, dynamic>{
        'symbol': symbol,
        'interval': restInterval,
        if (limit != null) 'limit': limit,
      };
      if (endTime != null) {
        final rangeEnd = endTime - 1;
        queryParameters['endTime'] = rangeEnd;
        if (limit != null) {
          final step = MexcIntervalAdapter.spotCandleDurationMs(restInterval);
          final start = rangeEnd - limit * step - step;
          queryParameters['startTime'] = start < 0 ? 0 : start;
        }
      }

      final response = await client.get(
        '/api/v3/klines',
        queryParameters: queryParameters,
      );

      if (response.statusCode == 200) {
        final List<dynamic> klines = response.data;
        final candles = klines
            .map((k) => CandlestickData.fromJson(k, exchange: Exchange.mexc))
            .toList();
        // MEXC spot /api/v3/klines returns oldest-first (same as Binance).
        // Reverse so the list is newest-first, matching chart_bloc expectations.
        return candles.reversed.toList();
      }

      throw Exception(
          '${'exchange.errors.failedToFetchKlines'.tr()}: ${response.statusCode}');
    } on DioException catch (e) {
      throw handleDioError(e);
    } catch (e) {
      throw Exception('exchange.errors.failedToFetchKlinesWithError'
          .tr(namedArgs: {'error': e.toString()}));
    }
  }

  @override
  List<String> getSupportedIntervals() {
    return MexcIntervalAdapter.getSupportedIntervals();
  }
}
