import 'package:dio/dio.dart';
import 'package:delivery/core/MainWidgets/dialogs/toast_dialogs.dart';
import 'package:delivery/core/helpers/hive_helper.dart';
import 'package:delivery/core/socket/socket_manager.dart';
import 'package:delivery/l10n/app_localizations.dart';
import 'package:delivery/routes/app_pages.dart';
import 'package:delivery/routes/app_routes.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Add Authorization header if token exists

    final token = HiveHelper.getToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    // Add common headers
    options.headers['Content-Type'] = 'application/json';
    options.headers['Accept'] = 'application/json';

    // Add language header
    final language = HiveHelper.getLanguage() ?? 'ar';
    options.headers['Accept-Language'] = language;

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) async {
    // Check for unauthorized in response body
    if (response.data != null && response.data is Map<String, dynamic>) {
      final data = response.data as Map<String, dynamic>;
      
      // Check if response contains unauthorized key or 401 status
      if ((data['code'] == 401 || response.statusCode == 401) || 
          data['key'] == 'unauthorized') {
        await _handleTokenExpiry();
        
        // Don't pass the response, let the UI know about logout
        return;
      }
    }
    
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Handle 401 Unauthorized - Token expired
    if (err.response?.statusCode == 401) {
      await _handleTokenExpiry();
    }
    
    // Also check response body for unauthorized key
    if (err.response?.data != null && err.response?.data is Map<String, dynamic>) {
      final data = err.response?.data as Map<String, dynamic>;
      if (data['key'] == 'unauthorized' || data['code'] == 401) {
        await _handleTokenExpiry();
      }
    }

    handler.next(err);
  }

  Future<void> _handleTokenExpiry() async {

      
        SocketManager().disconnect();

      
      await HiveHelper.clearAllData();
      await HiveHelper.clearToken();
      await HiveHelper.clearPhone();
      await HiveHelper.clearDriverId();
      await HiveHelper.clearProfileData();
      await HiveHelper.clearSocketStatus();
      await HiveHelper.clearDriverAvailability();
      await HiveHelper.clearCurrentTrip();

      // Get language from Hive and create localized instance
      final code = HiveHelper.getLanguage() ?? 'ar';
      final langCode = Locale(code);
      final locale = lookupAppLocalizations(langCode);

      Future.delayed(const Duration(milliseconds: 100), () {
        Dialogs.showFailedToast(message: locale.session_expired);
        AppRoutes.router.go(Routes.login);
        HiveHelper.clearAllData();
      });
      

  }
}

class RetryInterceptor extends Interceptor {
  final int maxRetries;
  final Duration retryDelay;

  RetryInterceptor({
    this.maxRetries = 3,
    this.retryDelay = const Duration(seconds: 1),
  });

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final extra = err.requestOptions.extra;
    final retryCount = extra['retry_count'] ?? 0;

    if (retryCount < maxRetries && _shouldRetry(err)) {
      extra['retry_count'] = retryCount + 1;

      await Future.delayed(retryDelay);

        final dio = Dio();
        final response = await dio.fetch(
          err.requestOptions.copyWith(extra: extra),
        );
        handler.resolve(response);
        return;

    }

    handler.next(err);
  }

  bool _shouldRetry(DioException err) {
    // Retry for network errors and server errors (5xx)
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        return statusCode != null && statusCode >= 500;
      default:
        return false;
    }
  }
}

class CacheInterceptor extends Interceptor {
  final Map<String, CachedResponse> _cache = {};
  final Duration cacheDuration;

  CacheInterceptor({this.cacheDuration = const Duration(minutes: 5)});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Only cache GET requests
    if (options.method.toUpperCase() != 'GET') {
      handler.next(options);
      return;
    }

    final cacheKey = _generateCacheKey(options);
    final cachedResponse = _cache[cacheKey];

    if (cachedResponse != null && !cachedResponse.isExpired) {
      // Return cached response
      handler.resolve(cachedResponse.response);
      return;
    }

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Cache successful GET responses
    if (response.requestOptions.method.toUpperCase() == 'GET' &&
        response.statusCode == 200) {
      final cacheKey = _generateCacheKey(response.requestOptions);
      _cache[cacheKey] = CachedResponse(
        response: response,
        timestamp: DateTime.now(),
        duration: cacheDuration,
      );
    }

    handler.next(response);
  }

  String _generateCacheKey(RequestOptions options) {
    final uri = options.uri.toString();
    final headers = options.headers.toString();
    return '$uri-$headers';
  }

  void clearCache() {
    _cache.clear();
  }
}

class CachedResponse {
  final Response response;
  final DateTime timestamp;
  final Duration duration;

  CachedResponse({
    required this.response,
    required this.timestamp,
    required this.duration,
  });

  bool get isExpired => DateTime.now().difference(timestamp) > duration;
}

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      if (options.data != null) {
      }
      if (options.queryParameters.isNotEmpty) {
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {

    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {

      if (err.response?.data != null) {
      }
    }
    handler.next(err);
  }
}
