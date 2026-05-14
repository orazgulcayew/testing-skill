import 'dart:convert';

import 'package:coinalarm/core/api/api_response_model.dart';
import 'package:coinalarm/core/api/interceptors/refresh_token_interceptor.dart';
import 'package:coinalarm/features/auth/data/services/device_info_service.dart';
import 'package:coinalarm/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static const String _tokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _settingsKey = SettingsBloc.settingsKey;

  late final Dio _dio;
  final SharedPreferences _prefs;
  final DeviceInfoService _deviceInfoService;

  static const String baseUrl = 'https://api.coinalarm.app';
  static const String exchangeWebProxyBaseUrl = 'https://proxy.coinalarm.app';
  static const String _apiUrl = '$baseUrl/api';

  bool get hasToken => _prefs.getString(_tokenKey) != null;
  String? get accessToken => _prefs.getString(_tokenKey);
  String? get refreshToken => _prefs.getString(_refreshTokenKey);

  String get deviceId => _deviceInfoService.deviceId;

  String get _acceptLanguage {
    final jsonString = _prefs.getString(_settingsKey);
    if (jsonString != null) {
      try {
        final json = jsonDecode(jsonString) as Map<String, dynamic>;
        final code = json['languageCode'] as String?;
        if (code != null && code.isNotEmpty) return code;
      } catch (_) {}
    }
    final systemCode = PlatformDispatcher.instance.locale.languageCode;
    return systemCode.isNotEmpty ? systemCode : 'en';
  }

  Map<String, dynamic> get _defaultHeaders {
    final headers = <String, dynamic>{'Content-Type': 'application/json'};
    headers['x-device-id'] = deviceId;
    return headers;
  }

  ApiClient(this._prefs, this._deviceInfoService) {
    _dio = Dio(
      BaseOptions(
        baseUrl: _apiUrl,
        headers: _defaultHeaders,
        // Add timeouts
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 120),
        sendTimeout: const Duration(seconds: 30),
      ),
    );

    // Add retry interceptor
    _dio.interceptors.addAll([
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.headers['x-device-id'] = deviceId;
          options.headers['Accept-Language'] = _acceptLanguage;
          if (kIsWeb && options.method == 'GET' && options.data == null) {
            options.sendTimeout = null;
          }
          handler.next(options);
        },
      ),
      RetryInterceptor(
        dio: _dio,
        logPrint: print,
        retries: 3,
        retryDelays: const [
          Duration(seconds: 1),
          Duration(seconds: 2),
          Duration(seconds: 3),
        ],
      ),
      RefreshTokenInterceptor(
        prefs: _prefs,
        refreshTokenCallback: () async {
          final refreshToken = _prefs.getString(_refreshTokenKey);
          if (refreshToken == null) {
            return null;
          }
          final response = await _dio.post(
            '/auth/refresh-token',
            data: {'refreshToken': refreshToken},
          );

          if (response.statusCode == 200) {
            return {
              'accessToken': response.data['data']['accessToken'],
              'refreshToken': response.data['data']['refreshToken'],
            };
          }
          return null;
        },
      ),
      if (kDebugMode)
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseHeader: true,
          responseBody: true,
        ),
      _errorInterceptor(),
    ]);
  }
  // Error interceptor
  Interceptor _errorInterceptor() {
    return InterceptorsWrapper(
      onError: (error, handler) async {
        return handler.next(_handleError(error));
      },
    );
  }

  // Handle error responses
  DioException _handleError(DioException error) {
    // No response from server (network error)
    if (error.response == null) {
      return DioException(
        requestOptions: error.requestOptions,
        error: 'Network error occurred. Please check your connection.',
      );
    }

    // Response exists but might be in different formats
    final responseData = error.response?.data;

    if (responseData is Map<String, dynamic>) {
      // Handle structured error response
      final message =
          responseData['message'] as String? ??
          responseData['error'] as String? ??
          'Unknown error occurred';

      return DioException(
        requestOptions: error.requestOptions,
        response: error.response,
        error: message,
      );
    } else if (responseData is String) {
      // Handle string error response
      return DioException(
        requestOptions: error.requestOptions,
        response: error.response,
        error: responseData,
      );
    }

    // Default error handling
    return DioException(
      requestOptions: error.requestOptions,
      response: error.response,
      error: error.message ?? 'Unknown error occurred',
    );
  }

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _prefs.setString(_tokenKey, accessToken);
    await _prefs.setString(_refreshTokenKey, refreshToken);
  }

  Future<void> clearTokens() async {
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_refreshTokenKey);
  }

  /// GET request for streaming responses (SSE, etc.)
  /// Returns raw Response for handling streams
  Future<Response> getStream(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Options? options,
  }) async {
    final mergedHeaders = <String, dynamic>{..._dio.options.headers};
    mergedHeaders.addAll(headers ?? {});
    mergedHeaders['x-device-id'] = deviceId;

    final baseOptions = options ?? Options();

    Duration? sendTimeoutValue;
    if (kIsWeb) {
      sendTimeoutValue = null;
    } else {
      sendTimeoutValue =
          baseOptions.sendTimeout ??
          _dio.options.sendTimeout ??
          const Duration(seconds: 30);
    }

    final mergedOptions = Options(
      method: baseOptions.method,
      sendTimeout: sendTimeoutValue,
      receiveTimeout: baseOptions.receiveTimeout ?? _dio.options.receiveTimeout,
      responseType: baseOptions.responseType ?? ResponseType.stream,
      validateStatus: baseOptions.validateStatus,
      receiveDataWhenStatusError: baseOptions.receiveDataWhenStatusError,
      followRedirects: baseOptions.followRedirects,
      maxRedirects: baseOptions.maxRedirects,
      persistentConnection: baseOptions.persistentConnection,
      requestEncoder: baseOptions.requestEncoder,
      responseDecoder: baseOptions.responseDecoder,
      listFormat: baseOptions.listFormat,
      headers: mergedHeaders,
      extra: baseOptions.extra,
      contentType: baseOptions.contentType,
    );

    return await _dio.get(
      path,
      queryParameters: queryParameters,
      options: mergedOptions,
    );
  }

  /// Generic GET request that returns an ApiResponse
  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
    Map<String, dynamic>? headers,
    Options? options,
  }) async {
    try {
      _dio.options.headers.addAll(headers ?? {});

      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );

      // Handle both wrapped and unwrapped responses
      final responseData = response.data;

      if (responseData is Map<String, dynamic> &&
          (responseData.containsKey('data') ||
              responseData.containsKey('success'))) {
        return ApiResponse<T>.fromJson(
          responseData,
          fromJson ?? (json) => json as T,
        );
      }

      // Handle direct response (not wrapped in ApiResponse format)
      return ApiResponse.success(
        data: fromJson != null ? fromJson(responseData) : responseData as T,
      );
    } on DioException catch (e) {
      final errorMessage = e.error is String
          ? e.error as String
          : e.message ?? 'Unknown error occurred';
      return ApiResponse<T>.error(
        message: errorMessage,
        code: 'request_failed',
      );
    } catch (e) {
      return ApiResponse<T>.error(message: e.toString(), code: 'parsing_error');
    }
  }

  /// Generic POST request that returns an ApiResponse
  Future<ApiResponse<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
      );

      // Handle both wrapped and unwrapped responses
      final responseData = response.data;
      if (responseData is Map<String, dynamic> &&
          (responseData.containsKey('data') ||
              responseData.containsKey('success'))) {
        return ApiResponse<T>.fromJson(
          responseData,
          fromJson ?? (json) => json as T,
        );
      }

      // Handle direct response (not wrapped in ApiResponse format)
      return ApiResponse.success(
        data: fromJson != null ? fromJson(responseData) : responseData as T,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 426 && e.response != null) {
        return ApiResponse<T>.fromJson(
          e.response?.data ?? {},
          fromJson ?? (json) => json as T,
        );
      }

      final errorMessage = e.error is String
          ? e.error as String
          : e.message ?? 'Unknown error occurred';
      return ApiResponse<T>.error(
        message: errorMessage,
        code: 'request_failed',
      );
    } catch (e) {
      return ApiResponse<T>.error(message: e.toString(), code: 'parsing_error');
    }
  }

  /// Generic PUT request that returns an ApiResponse
  Future<ApiResponse<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
      );

      // Handle both wrapped and unwrapped responses
      final responseData = response.data;
      if (responseData is Map<String, dynamic> &&
          (responseData.containsKey('data') ||
              responseData.containsKey('success'))) {
        return ApiResponse<T>.fromJson(
          responseData,
          fromJson ?? (json) => json as T,
        );
      }

      // Handle direct response (not wrapped in ApiResponse format)
      return ApiResponse.success(
        data: fromJson != null ? fromJson(responseData) : responseData as T,
      );
    } on DioException catch (e) {
      final errorMessage = e.error is String
          ? e.error as String
          : e.message ?? 'Unknown error occurred';
      return ApiResponse<T>.error(
        message: errorMessage,
        code: 'request_failed',
      );
    } catch (e) {
      return ApiResponse<T>.error(message: e.toString(), code: 'parsing_error');
    }
  }

  /// Generic PUT request that returns an ApiResponse
  Future<ApiResponse<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.patch(
        path,
        data: data,
        queryParameters: queryParameters,
      );

      // Handle both wrapped and unwrapped responses
      final responseData = response.data;
      if (responseData is Map<String, dynamic> &&
          (responseData.containsKey('data') ||
              responseData.containsKey('success'))) {
        return ApiResponse<T>.fromJson(
          responseData,
          fromJson ?? (json) => json as T,
        );
      }

      // Handle direct response (not wrapped in ApiResponse format)
      return ApiResponse.success(
        data: fromJson != null ? fromJson(responseData) : responseData as T,
      );
    } on DioException catch (e) {
      final errorMessage = e.error is String
          ? e.error as String
          : e.message ?? 'Unknown error occurred';
      return ApiResponse<T>.error(
        message: errorMessage,
        code: 'request_failed',
      );
    } catch (e) {
      return ApiResponse<T>.error(message: e.toString(), code: 'parsing_error');
    }
  }

  /// Generic DELETE request that returns an ApiResponse
  Future<ApiResponse<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final response = await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
      );

      // Handle both wrapped and unwrapped responses
      final responseData = response.data;
      if (responseData is Map<String, dynamic> &&
          (responseData.containsKey('data') ||
              responseData.containsKey('success'))) {
        return ApiResponse<T>.fromJson(
          responseData,
          fromJson ?? (json) => json as T,
        );
      }

      // Handle direct response (not wrapped in ApiResponse format)
      return ApiResponse.success(
        data: fromJson != null ? fromJson(responseData) : responseData as T,
      );
    } on DioException catch (e) {
      final errorMessage = e.error is String
          ? e.error as String
          : e.message ?? 'Unknown error occurred';
      return ApiResponse<T>.error(
        message: errorMessage,
        code: 'request_failed',
      );
    } catch (e) {
      return ApiResponse<T>.error(message: e.toString(), code: 'parsing_error');
    }
  }
}
