import 'api_response.dart';
class ResponseHandler {
  static ApiResponse<T> handleResponse<T>({
    required ApiResponse response,
    T Function(dynamic data)? onSuccess,
    Map<int, String>? customMessages,
  }) {
    final statusCode = response.statusCode;

    if (statusCode != null && statusCode >= 200 && statusCode < 300) {
      T? data;

      if (onSuccess != null) {
        try {
          data = onSuccess(response.data);
        } catch (e) {
          return ApiResponse(
            message: 'Failed to parse response data: $e',
            status: false,
            statusCode: statusCode,
          );
        }
      } else {
        data = response.data as T?;
      }


      return ApiResponse(
        data: data,
        message: response.message,
        status: response
            .status, // Use the status from the API response, not force true
        statusCode: statusCode,
      );
    }

    if (customMessages != null && customMessages.containsKey(statusCode)) {
      return ApiResponse(
        message: customMessages[statusCode],
        status: false,
        statusCode: statusCode,
      );
    }

    return _handleErrorStatusCode(response);
  }

  static ApiResponse<T> _handleErrorStatusCode<T>(ApiResponse response) {
    final statusCode = response.statusCode;
    String? message = response.message;

    switch (statusCode) {
      case 400:
        message ??= 'Bad request - Invalid data provided';
        break;
      case 401:
        message ??= 'Unauthorized - Please login again';
        break;
      case 403:
        message ??= 'Forbidden - You don\'t have permission';
        break;
      case 404:
        message ??= 'Not found - Resource doesn\'t exist';
        break;
      case 422:
        message ??= 'Validation error - Please check your input';
        break;
      case 500:
        message ??= 'Server error - Please try again later';
        break;
      case 503:
        message ??= 'Service unavailable - Please try again later';
        break;
      default:
        message ??= 'An error occurred - Status code: $statusCode';
    }

    return ApiResponse(message: message, status: false, statusCode: statusCode);
  }

  static ApiResponse<T> handleSimpleResponse<T>(
    ApiResponse response, {
    Map<int, String>? customMessages,
  }) {
    return handleResponse<T>(
      response: response,
      customMessages: customMessages,
    );
  }

  static ApiResponse<T> handleDataResponse<T>({
    required ApiResponse response,
    required T Function(dynamic data) parser,
    Map<int, String>? customMessages,
  }) {
    return handleResponse<T>(
      response: response,
      onSuccess: parser,
      customMessages: customMessages,
    );
  }

  static ApiResponse<List<T>> handleListResponse<T>({
    required ApiResponse response,
    required T Function(Map<String, dynamic> item) itemParser,
    String? listKey,
    Map<int, String>? customMessages,
  }) {
    return handleResponse<List<T>>(
      response: response,
      onSuccess: (data) {
        List<dynamic> items;

        if (listKey != null && data is Map<String, dynamic>) {
          items = data[listKey] as List<dynamic>;
        } else if (data is List<dynamic>) {
          items = data;
        } else {
          throw Exception('Response data is not a list');
        }

        return items
            .map((item) => itemParser(item as Map<String, dynamic>))
            .toList();
      },
      customMessages: customMessages,
    );
  }
}
