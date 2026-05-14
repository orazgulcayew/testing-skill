import 'package:coinalarm/core/api/api_client.dart';
import 'package:coinalarm/exchanges/core/adapters/exchange_interval_adapter.dart';
import 'package:coinalarm/exchanges/core/models/exchange_info.dart';
import 'package:coinalarm/exchanges/exchange_service.dart';
import 'package:coinalarm/exchanges/upbit/upbit_interval_adapter.dart';
import 'package:coinalarm/features/chart/data/models/candlestick.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';

class UpbitSpotService extends ExchangeService {
  final Dio _dio = Dio();
  final UpbitIntervalAdapter _intervalAdapter = UpbitIntervalAdapter();

  @override
  Exchange get exchange => Exchange.upbit;

  @override
  MarketCategory get marketCategory => MarketCategory.spot;

  @override
  String get baseUrl => 'https://api.upbit.com';

  @override
  ExchangeIntervalAdapter get intervalAdapter => _intervalAdapter;

  @override
  Dio get client => _dio;

  @override
  void configureClient() {
    client.options.baseUrl = kIsWeb
        ? '${ApiClient.exchangeWebProxyBaseUrl}/upbit'
        : baseUrl;
  }

  // Upbit returns a maximum of 200 candles per request
  @override
  int get klinePageSize => 200;

  @override
  Future<List<CandlestickData>> getKlines({
    required String symbol,
    required String interval,
    int? limit,
    int? endTime,
  }) async {
    try {
      final pathSegment = convertIntervalToExchangeFormat(interval);

      String? toParam;
      if (endTime != null) {
        toParam = UpbitSpotService._formatUpbitToExclusive(endTime);
      }

      final response = await client.get(
        '/v1/candles/$pathSegment',
        queryParameters: {
          'market': symbol,
          if (limit != null) 'count': limit,
          if (toParam != null) 'to': toParam,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> candles = response.data;
        return candles
            .map((c) => CandlestickData.fromJson(c, exchange: exchange))
            .toList();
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
    return UpbitIntervalAdapter.getSupportedIntervals();
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _formatUpbitToExclusive(int endTimeMs) {
    final d = DateTime.fromMillisecondsSinceEpoch(endTimeMs, isUtc: true);
    return '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}T${_two(d.hour)}:${_two(d.minute)}:${_two(d.second)}Z';
  }
}
