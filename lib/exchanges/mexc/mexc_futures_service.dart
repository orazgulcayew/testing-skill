import 'package:coinalarm/core/api/api_client.dart';
import 'package:coinalarm/exchanges/core/adapters/exchange_interval_adapter.dart';
import 'package:coinalarm/exchanges/core/models/exchange_info.dart';
import 'package:coinalarm/exchanges/exchange_service.dart';
import 'package:coinalarm/exchanges/mexc/mexc_interval_adapter.dart';
import 'package:coinalarm/features/chart/data/models/candlestick.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';

class MexcFuturesService extends ExchangeService {
  final Dio _dio = Dio();
  final MexcIntervalAdapter _intervalAdapter = MexcIntervalAdapter();

  @override
  Exchange get exchange => Exchange.mexc;

  @override
  MarketCategory get marketCategory => MarketCategory.futures;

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

  /// Normalize CCXT-style symbol (e.g. 'BTC/USDT:USDT') to MEXC contract
  /// format (e.g. 'BTC_USDT').
  static String normalizeSymbol(String symbol) {
    // Already underscore-separated
    if (symbol.contains('_')) return symbol;
    // Remove leverage suffix (e.g. :USDT)
    final base = symbol.split(':').first;
    return base.replaceAll('/', '_');
  }

  @override
  Future<List<CandlestickData>> getKlines({
    required String symbol,
    required String interval,
    int? limit,
    int? endTime,
  }) async {
    try {
      final mexcSymbol = normalizeSymbol(symbol);
      final mexcInterval = convertIntervalToExchangeFormat(interval);

      final response = await client.get(
        '/api/v1/contract/kline/$mexcSymbol',
        queryParameters: {
          'interval': mexcInterval,
          if (limit != null) 'limit': limit,
          // Contract REST uses seconds, not milliseconds
          if (endTime != null) 'end': endTime ~/ 1000,
        },
      );

      if (response.data['success'] == true) {
        final data = response.data['data'] as Map<String, dynamic>;
        return _zipArrays(data);
      }

      throw Exception(
          '${'exchange.errors.failedToFetchKlines'.tr()}: ${response.data['message']}');
    } on DioException catch (e) {
      throw handleDioError(e);
    } catch (e) {
      throw Exception('exchange.errors.failedToFetchKlinesWithError'
          .tr(namedArgs: {'error': e.toString()}));
    }
  }

  /// Zip the parallel arrays from /api/v1/contract/kline into CandlestickData.
  /// The contract endpoint returns newest-first, so we reverse to match expectations.
  List<CandlestickData> _zipArrays(Map<String, dynamic> data) {
    final times = data['time'] as List<dynamic>;
    final opens = data['open'] as List<dynamic>;
    final highs = data['high'] as List<dynamic>;
    final lows = data['low'] as List<dynamic>;
    final closes = data['close'] as List<dynamic>;
    final volumes =
        data['vol'] as List<dynamic>? ?? data['volume'] as List<dynamic>? ?? [];

    final candles = <CandlestickData>[];
    for (var i = 0; i < times.length; i++) {
      candles.add(CandlestickData(
        timestamp: DateTime.fromMillisecondsSinceEpoch(
          (times[i] as num).toInt() * 1000,
        ),
        open: _parseDouble(opens[i]),
        high: _parseDouble(highs[i]),
        low: _parseDouble(lows[i]),
        close: _parseDouble(closes[i]),
        volume: i < volumes.length ? _parseDouble(volumes[i]) : 0.0,
      ));
    }
    // Contract returns oldest-first — reverse to newest-first
    return candles.reversed.toList();
  }

  static double _parseDouble(dynamic v) {
    if (v is num) return v.toDouble();
    return double.parse(v.toString());
  }

  @override
  List<String> getSupportedIntervals() {
    return MexcIntervalAdapter.getSupportedIntervals();
  }
}
