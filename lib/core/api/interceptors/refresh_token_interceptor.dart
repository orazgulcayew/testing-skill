import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef TokenRefreshCallback = Future<Map<String, String>?> Function();

/// A Dio interceptor that handles token refresh logic.
/// Use [refreshTokenCallback] to provide how to refresh your tokens.
/// It saves new tokens to SharedPreferences or calls [onTokensRefreshed] if provided.
class RefreshTokenInterceptor extends Interceptor {
  final SharedPreferences prefs;
  final TokenRefreshCallback refreshTokenCallback;
  final String accessTokenKey;
  final String refreshTokenKey;
  final void Function(String accessToken, String refreshToken)?
      onTokensRefreshed;

  RefreshTokenInterceptor({
    required this.prefs,
    required this.refreshTokenCallback,
    this.accessTokenKey = 'access_token',
    this.refreshTokenKey = 'refresh_token',
    this.onTokensRefreshed,
  });

  bool _isRefreshing = false;
  final List<void Function()> _retryQueue = [];

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Only refresh on 403 error
    if (_shouldAttemptRefresh(err)) {
      // Prevent infinite loop
      if (err.requestOptions.path.endsWith('/auth/refresh-token')) {
        return handler.next(err);
      }

      // Try refreshing the token only once at a time
      if (_isRefreshing) {
        // Queue requests while a refresh is in progress
        _retryQueue.add(() {
          _retry(err, handler);
        });
        return;
      }

      _isRefreshing = true;

      try {
        final tokens = await refreshTokenCallback();
        if (tokens != null &&
            tokens['accessToken'] != null &&
            tokens['refreshToken'] != null) {
          await prefs.setString(accessTokenKey, tokens['accessToken']!);
          await prefs.setString(refreshTokenKey, tokens['refreshToken']!);

          if (onTokensRefreshed != null) {
            onTokensRefreshed!(tokens['accessToken']!, tokens['refreshToken']!);
          }
          // Retry original request with new token
          await _retry(err, handler);

          // Retry any requests queued during refresh
          for (final retryFunc in _retryQueue) {
            retryFunc();
          }
          _retryQueue.clear();
          _isRefreshing = false;
          return;
        } else {
          await _clearTokens();
          handler.next(err);
          _isRefreshing = false;
        }
      } catch (e) {
        await _clearTokens();
        handler.next(err);
        _isRefreshing = false;
      }
    } else {
      // Non-403 or non-refreshable errors just forward
      handler.next(err);
    }
  }

  bool _shouldAttemptRefresh(DioException err) {
    return err.response?.statusCode == 403;
  }

  Future<void> _retry(DioException err, ErrorInterceptorHandler handler) async {
    final Dio dio = err.requestOptions.extra['dio'] ?? Dio();
    final accessToken = prefs.getString(accessTokenKey);
    final originalOptions = err.requestOptions;

    if (accessToken != null) {
      originalOptions.headers['Authorization'] = 'Bearer $accessToken';
    }
    try {
      final response = await dio.fetch(originalOptions);
      handler.resolve(response);
    } catch (e) {
      handler.next(err);
    }
  }

  Future<void> _clearTokens() async {
    await prefs.remove(accessTokenKey);
    await prefs.remove(refreshTokenKey);
  }

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final accessToken = prefs.getString(accessTokenKey);
    if (accessToken != null && options.headers['Authorization'] == null) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    handler.next(options);
  }
}
