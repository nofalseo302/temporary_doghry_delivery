import 'package:dio/dio.dart';

class NetworkException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  NetworkException({required this.message, this.statusCode, this.data});

  @override
  String toString() {
    return 'NetworkException: $message (Status Code: $statusCode)';
  }
}

class NetworkExceptionHandler {
  static NetworkException handleDioException(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
        return NetworkException(
          message: 'Connection timeout. Please check your internet connection.',
          statusCode: null,
        );

      case DioExceptionType.sendTimeout:
        return NetworkException(
          message: 'Send timeout. Please try again.',
          statusCode: null,
        );

      case DioExceptionType.receiveTimeout:
        return NetworkException(
          message: 'Receive timeout. Please try again.',
          statusCode: null,
        );

      case DioExceptionType.badResponse:
        return _handleStatusCodeException(exception);

      case DioExceptionType.cancel:
        return NetworkException(
          message: 'Request was cancelled.',
          statusCode: null,
        );

      case DioExceptionType.connectionError:
        return NetworkException(
          message: 'No internet connection. Please check your network.',
          statusCode: null,
        );

      default:
        return NetworkException(
          message: 'An unexpected error occurred: ${exception.message}',
          statusCode: null,
        );
    }
  }

  static NetworkException _handleStatusCodeException(DioException exception) {
    final statusCode = exception.response?.statusCode;
    final data = exception.response?.data;

    switch (statusCode) {
      case 400:
        return NetworkException(
          message: _extractErrorMessage(data) ?? 'Bad request.',
          statusCode: statusCode,
          data: data,
        );

      case 401:
        return NetworkException(
          message: 'Unauthorized. Please login again.',
          statusCode: statusCode,
          data: data,
        );

      case 403:
        return NetworkException(
          message: 'Access forbidden.',
          statusCode: statusCode,
          data: data,
        );

      case 404:
        return NetworkException(
          message: 'Resource not found.',
          statusCode: statusCode,
          data: data,
        );

      case 422:
        return NetworkException(
          message: _extractErrorMessage(data) ?? 'Validation error.',
          statusCode: statusCode,
          data: data,
        );

      case 500:
        return NetworkException(
          message: 'Internal server error. Please try again later.',
          statusCode: statusCode,
          data: data,
        );

      case 502:
        return NetworkException(
          message: 'Bad gateway. Server is temporarily unavailable.',
          statusCode: statusCode,
          data: data,
        );

      case 503:
        return NetworkException(
          message: 'Service unavailable. Please try again later.',
          statusCode: statusCode,
          data: data,
        );

      default:
        return NetworkException(
          message:
              _extractErrorMessage(data) ??
              'An error occurred (Code: $statusCode).',
          statusCode: statusCode,
          data: data,
        );
    }
  }

  static String? _extractErrorMessage(dynamic data) {
    if (data == null) return null;

    if (data is Map<String, dynamic>) {
      // Try different common error message keys
      if (data.containsKey('message')) {
        return data['message'] as String?;
      }
      if (data.containsKey('error')) {
        final error = data['error'];
        if (error is String) return error;
        if (error is Map && error.containsKey('message')) {
          return error['message'] as String?;
        }
      }
      if (data.containsKey('errors')) {
        final errors = data['errors'];
        if (errors is List && errors.isNotEmpty) {
          return errors.first.toString();
        }
        if (errors is Map) {
          final firstError = errors.values.first;
          if (firstError is List) {
            return firstError.first.toString();
          }
          return firstError.toString();
        }
      }
    }

    return null;
  }
}
