import 'package:coinalarm/exchanges/core/adapters/exchange_interval_adapter.dart';
import 'package:coinalarm/exchanges/core/models/exchange_info.dart';
import 'package:coinalarm/exchanges/exchange_service.dart';
import 'package:coinalarm/exchanges/okx/okx_interval_adapter.dart';
import 'package:coinalarm/features/chart/data/models/candlestick.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';

class OkxSpotService extends ExchangeService {
  final Dio _dio = Dio();
  final OkxIntervalAdapter _intervalAdapter = OkxIntervalAdapter();

  @override
  Exchange get exchange => Exchange.okx;

  @override
  MarketCategory get marketCategory => MarketCategory.spot;

  @override
  String get baseUrl => 'https://www.okx.com';

  @override
  ExchangeIntervalAdapter get intervalAdapter => _intervalAdapter;

  @override
  Dio get client => _dio;

  @override
  int get klinePageSize => 300;

  @override
  void configureClient() {
    super.configureClient();
    _dio.options.baseUrl = baseUrl;
  }

  @override
  Future<List<CandlestickData>> getKlines({
    required String symbol,
    required String interval,
    int? limit,
    int? endTime,
  }) async {
    try {
      final okxBar = convertIntervalToExchangeFormat(interval);

      final response = await client.get(
        '/api/v5/market/history-candles',
        queryParameters: {
          'instId': symbol,
          'bar': okxBar,
          if (limit != null) 'limit': limit,
          // 'after' = return candles older than this ts (for load-more pagination)
          if (endTime != null) 'after': endTime,
        },
      );

      if (response.data['code'] == '0') {
        final List<dynamic> klines = response.data['data'];
        // OKX returns newest-first — keep that order; chart_bloc expects newest-first
        return klines
            .map((kline) => CandlestickData.fromJson(kline, exchange: exchange))
            .toList();
      }

      throw Exception(
          '${'exchange.errors.failedToFetchKlines'.tr()}: ${response.data['msg']}');
    } on DioException catch (e) {
      throw handleDioError(e);
    } catch (e) {
      throw Exception('exchange.errors.failedToFetchKlinesWithError'
          .tr(namedArgs: {'error': e.toString()}));
    }
  }

  @override
  List<String> getSupportedIntervals() {
    return OkxIntervalAdapter.getSupportedIntervals();
  }
}
