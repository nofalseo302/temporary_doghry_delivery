import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'api_endpoints.dart';
import 'api_interceptors.dart';

class NetworkClient {
  static NetworkClient? _instance;
  late Dio _dio;

  NetworkClient._internal() {
    _dio = Dio();
    _setupDio();
  }

  static NetworkClient get instance {
    _instance ??= NetworkClient._internal();
    return _instance!;
  }

  Dio get dio => _dio;

  void _setupDio() {
    // Base options
    _dio.options = BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    // Add interceptors
    _dio.interceptors.addAll([
      AuthInterceptor(),
      RetryInterceptor(),
      CacheInterceptor(),
    ]);

    // Add logging interceptor only in debug mode
    if (kDebugMode) {
      _dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          responseHeader: false,
          error: true,
          compact: true,
          maxWidth: 90,
        ),
      );
    }
  }

  // Method to update base URL if needed
  void updateBaseUrl(String newBaseUrl) {
    _dio.options.baseUrl = newBaseUrl;
  }

  // Method to add custom interceptor
  void addInterceptor(Interceptor interceptor) {
    _dio.interceptors.add(interceptor);
  }

  // Method to remove all interceptors
  void clearInterceptors() {
    _dio.interceptors.clear();
    _setupDio(); // Re-add default interceptors
  }

  // Method to create a new Dio instance with custom configuration
  Dio createCustomDio({
    String? baseUrl,
    Duration? connectTimeout,
    Duration? receiveTimeout,
    Duration? sendTimeout,
    Map<String, dynamic>? headers,
  }) {
    final customDio = Dio();

    customDio.options = BaseOptions(
      baseUrl: baseUrl ?? ApiEndpoints.baseUrl,
      connectTimeout: connectTimeout ?? const Duration(seconds: 30),
      receiveTimeout: receiveTimeout ?? const Duration(seconds: 30),
      sendTimeout: sendTimeout ?? const Duration(seconds: 30),
      headers:
          headers ??
          {'Content-Type': 'application/json', 'Accept': 'application/json'},
    );

    // Add basic interceptors to custom dio
    customDio.interceptors.addAll([
      AuthInterceptor(),
      if (kDebugMode) LoggingInterceptor(),
    ]);

    return customDio;
  }
}
