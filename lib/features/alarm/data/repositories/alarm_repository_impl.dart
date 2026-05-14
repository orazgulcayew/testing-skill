import 'package:coinalarm/core/api/api_client.dart';
import 'package:coinalarm/core/api/api_response_model.dart';

import '../models/alarm.dart';

abstract class AlarmRepository {
  Future<ApiResponse<List<Alarm>>> getAlarms();
  Future<ApiResponse<List<Alarm>>> getAlarmsByTicker(
    String tickerId, {
    bool activeOnly = true,
  });
  Future<ApiResponse<void>> deleteAlarm(String id);
  Future<ApiResponse<void>> toggleAlarm(String id, bool isActive);
  Future<ApiResponse<void>> updateAlarmPrice(String id, double price);
  Future<ApiResponse<Alarm>> createAlarm({
    required String tickerId,
    required double price,
    String triggerType = 'crossing',
    String frequency = 'once',
  });
}

class AlarmRepositoryImpl implements AlarmRepository {
  final ApiClient _apiClient;

  AlarmRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<ApiResponse<List<Alarm>>> getAlarms() async {
    return await _apiClient.get('/alarms', fromJson: (json) {
      return (json as List<dynamic>)
          .map((e) => Alarm.fromJson(e as Map<String, dynamic>))
          .toList();
    });
  }

  @override
  Future<ApiResponse<List<Alarm>>> getAlarmsByTicker(
    String tickerId, {
    bool activeOnly = true,
  }) async {
    final queryParams = <String, dynamic>{
      'tickerId': tickerId,
      if (activeOnly) 'active': 'true',
    };

    return await _apiClient.get('/alarms', queryParameters: queryParams,
        fromJson: (json) {
      return (json as List<dynamic>)
          .map((e) => Alarm.fromJson(e as Map<String, dynamic>))
          .toList();
    });
  }

  @override
  Future<ApiResponse<void>> deleteAlarm(String id) async {
    return await _apiClient.delete('/alarms/$id');
  }

  @override
  Future<ApiResponse<void>> toggleAlarm(String id, bool isActive) async {
    return await _apiClient.patch('/alarms/$id/status', data: {
      'isActive': isActive,
    });
  }

  @override
  Future<ApiResponse<void>> updateAlarmPrice(String id, double price) async {
    return await _apiClient.patch('/alarms/$id', data: {
      'price': price,
    });
  }

  @override
  Future<ApiResponse<Alarm>> createAlarm({
    required String tickerId,
    required double price,
    String triggerType = 'crossing',
    String frequency = 'once',
  }) async {
    return await _apiClient.post('/alarms',
        data: {
          "tickerId": tickerId,
          "price": price,
          "triggerType": triggerType,
          "frequency": frequency
        },
        fromJson: (json) => Alarm.fromJson(json as Map<String, dynamic>));
  }
}
