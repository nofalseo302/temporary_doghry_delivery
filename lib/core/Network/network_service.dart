import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

import 'api_response.dart';
import 'network_client.dart';
import 'network_exceptions.dart';

class NetworkService {
  static NetworkService? _instance;
  late Dio _dio;

  NetworkService._internal() {
    _dio = NetworkClient.instance.dio;
  }

  static NetworkService get instance {
    _instance ??= NetworkService._internal();
    return _instance!;
  }

  // GET request
  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(dynamic data)? fromJson,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
        options: Options(
            validateStatus: (status) => true,
            headers: headers),
        cancelToken: cancelToken,
      );

      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      throw NetworkExceptionHandler.handleDioException(e);
    } catch (e) {
      throw NetworkException(message: 'An unexpected error occurred: $e');
    }
  }

  // POST request
  Future<ApiResponse<T>> post<T>(
      String endpoint, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Map<String, dynamic>? headers,
        T Function(dynamic data)? fromJson,
        CancelToken? cancelToken,
      }) async {
    try {
      final response = await _dio.post(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: Options(
            headers: headers,
          validateStatus: (status) => true,
        ),
        cancelToken: cancelToken,
      );

      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      throw NetworkExceptionHandler.handleDioException(e);
    } on SocketException {
      throw NetworkException(message: 'No Internet connection');
    } on TimeoutException {
      throw NetworkException(message: 'The connection has timed out');
    } on FormatException {
      throw NetworkException(message: 'Bad response format');
    } catch (e) {
      throw NetworkException(message: 'An unexpected error occurred: $e');
    }
  }


  // PUT request
  Future<ApiResponse<T>> put<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(dynamic data)? fromJson,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.put(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          headers: headers,
          validateStatus: (status) => true,
        ),
        cancelToken: cancelToken,
      );

      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      throw NetworkExceptionHandler.handleDioException(e);
    } catch (e) {
      throw NetworkException(message: 'An unexpected error occurred: $e');
    }
  }

  // PATCH request
  Future<ApiResponse<T>> patch<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(dynamic data)? fromJson,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.patch(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          headers: headers,
          validateStatus: (status) => true,
        ),
        cancelToken: cancelToken,
      );

      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      throw NetworkExceptionHandler.handleDioException(e);
    } catch (e) {
      throw NetworkException(message: 'An unexpected error occurred: $e');
    }
  }

  // DELETE request
  Future<ApiResponse<T>> delete<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(dynamic data)? fromJson,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.delete(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          headers: headers,
          validateStatus: (status) => true,
        ),
        cancelToken: cancelToken,
      );

      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      throw NetworkExceptionHandler.handleDioException(e);
    } catch (e) {
      throw NetworkException(message: 'An unexpected error occurred: $e');
    }
  }

  Future<ApiResponse<T>> uploadFile<T>(
      String endpoint,
      String filePath, {
        String? fileName,
        String fileFieldName = 'file',
        Map<String, dynamic>? data,
        Map<String, dynamic>? queryParameters,
        Map<String, dynamic>? headers,
        T Function(dynamic data)? fromJson,
        ProgressCallback? onSendProgress,
        CancelToken? cancelToken,
      }) async {
    try {
      final formData = FormData();
      final file = await MultipartFile.fromFile(filePath, filename: fileName);
      formData.files.add(MapEntry(fileFieldName, file));

      if (data != null) {
        data.forEach((key, value) {
          formData.fields.add(MapEntry(key, value.toString()));
        });
      }

      final response = await _dio.post(
        endpoint,
        data: formData,
        queryParameters: queryParameters,
        options: Options(
          validateStatus: (status) => true,
          headers: {'Content-Type': 'multipart/form-logic', ...?headers},
        ),
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
      );

      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      throw NetworkExceptionHandler.handleDioException(e);
    } catch (e) {
      throw NetworkException(message: 'An unexpected error occurred: $e');
    }
  }
  Future<ApiResponse<T>> uploadFilePut<T>(
      String endpoint,
      String filePath, {
        String? fileName,
        String fileFieldName = 'file',
        Map<String, dynamic>? data,
        Map<String, dynamic>? queryParameters,
        Map<String, dynamic>? headers,
        T Function(dynamic data)? fromJson,
        ProgressCallback? onSendProgress,
        CancelToken? cancelToken,
      }) async {
    try {
      final formData = FormData();
      final file = await MultipartFile.fromFile(filePath, filename: fileName);
      formData.files.add(MapEntry(fileFieldName, file));

      if (data != null) {
        data.forEach((key, value) {
          formData.fields.add(MapEntry(key, value.toString()));
        });
      }

      final response = await _dio.put(
        endpoint,
        data: formData,
        queryParameters: queryParameters,
        options: Options(
          validateStatus: (status) => true,
          headers: {'Content-Type': 'multipart/form-logic', ...?headers},
        ),
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
      );

      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      throw NetworkExceptionHandler.handleDioException(e);
    } catch (e) {
      throw NetworkException(message: 'An unexpected error occurred: $e');
    }
  }

  Future<ApiResponse<T>> uploadTwoFils<T>(
      String endpoint, {
        required String filePath1,
        String? fileName1,
        String fileFieldName1 = 'file1',

        String? filePath2,
        String? fileName2,
        String fileFieldName2 = 'file2',

        Map<String, dynamic>? data,
        Map<String, dynamic>? queryParameters,
        Map<String, dynamic>? headers,
        T Function(dynamic data)? fromJson,
        ProgressCallback? onSendProgress,
        CancelToken? cancelToken,
      }) async {
    try {
      final formData = FormData();

      // file1
      final file1 = await MultipartFile.fromFile(
        filePath1,
        filename: fileName1 ?? filePath1.split('/').last,
      );
      formData.files.add(MapEntry(fileFieldName1, file1));

      // file2 (اختياري)
      if (filePath2 != null && filePath2.isNotEmpty) {
        final file2 = await MultipartFile.fromFile(
          filePath2,
          filename: fileName2 ?? filePath2.split('/').last,
        );
        formData.files.add(MapEntry(fileFieldName2, file2));
      }

      // extra fields
      if (data != null) {
        data.forEach((key, value) {
          formData.fields.add(MapEntry(key, value.toString()));
        });
      }

      final response = await _dio.post(
        endpoint,
        data: formData,
        queryParameters: queryParameters,
        options: Options(
          validateStatus: (status) => true,
          headers: {'Content-Type': 'multipart/form-logic', ...?headers},
        ),
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
      );

      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      throw NetworkExceptionHandler.handleDioException(e);
    } catch (e) {
      throw NetworkException(message: 'An unexpected error occurred: $e');
    }
  }
  Future<ApiResponse<T>> uploadTwoFilsPut<T>(
      String endpoint, {
        required String filePath1,
        String? fileName1,
        String fileFieldName1 = 'file1',

        String? filePath2,
        String? fileName2,
        String fileFieldName2 = 'file2',

        Map<String, dynamic>? data,
        Map<String, dynamic>? queryParameters,
        Map<String, dynamic>? headers,
        T Function(dynamic data)? fromJson,
        ProgressCallback? onSendProgress,
        CancelToken? cancelToken,
      }) async {
    try {
      final formData = FormData();

      // file1
      final file1 = await MultipartFile.fromFile(
        filePath1,
        filename: fileName1 ?? filePath1.split('/').last,
      );
      formData.files.add(MapEntry(fileFieldName1, file1));

      // file2 (اختياري)
      if (filePath2 != null && filePath2.isNotEmpty) {
        final file2 = await MultipartFile.fromFile(
          filePath2,
          filename: fileName2 ?? filePath2.split('/').last,
        );
        formData.files.add(MapEntry(fileFieldName2, file2));
      }

      // extra fields
      if (data != null) {
        data.forEach((key, value) {
          formData.fields.add(MapEntry(key, value.toString()));
        });
      }

      final response = await _dio.put(
        endpoint,
        data: formData,
        queryParameters: queryParameters,
        options: Options(
          validateStatus: (status) => true,
          headers: {'Content-Type': 'multipart/form-logic', ...?headers},
        ),
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
      );

      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      throw NetworkExceptionHandler.handleDioException(e);
    } catch (e) {
      throw NetworkException(message: 'An unexpected error occurred: $e');
    }
  }

  // Upload multiple files
  Future<ApiResponse<T>> uploadMultipleFiles<T>(
    String endpoint,
    List<String> filePaths, {
    List<String>? fileNames,
    String fileFieldName = 'images',
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(dynamic data)? fromJson,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final formData = FormData();

      // Add files
      for (int i = 0; i < filePaths.length; i++) {
        final file = await MultipartFile.fromFile(
          filePaths[i],
          filename:
              fileNames != null && i < fileNames.length ? fileNames[i] : null,
        );
        formData.files.add(MapEntry(fileFieldName, file));
      }

      // Add additional data
      if (data != null) {
        data.forEach((key, value) {
          formData.fields.add(MapEntry(key, value.toString()));
        });
      }

      final response = await _dio.post(
        endpoint,
        data: formData,
        queryParameters: queryParameters,
        options: Options(
          validateStatus: (status) => true,
          headers: {'Content-Type': 'multipart/form-logic', ...?headers},
        ),
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
      );

      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      throw NetworkExceptionHandler.handleDioException(e);
    } catch (e) {
      throw NetworkException(message: 'An unexpected error occurred: $e');
    }
  }
  // Upload multiple files put
  Future<ApiResponse<T>> uploadMultipleFilesPut<T>(
    String endpoint,
    List<String> filePaths, {
    List<String>? fileNames,
    String fileFieldName = 'images',
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(dynamic data)? fromJson,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final formData = FormData();

      // Add files
      for (int i = 0; i < filePaths.length; i++) {
        final file = await MultipartFile.fromFile(
          filePaths[i],
          filename:
              fileNames != null && i < fileNames.length ? fileNames[i] : null,
        );
        formData.files.add(MapEntry(fileFieldName, file));
      }

      // Add additional data
      if (data != null) {
        data.forEach((key, value) {
          formData.fields.add(MapEntry(key, value.toString()));
        });
      }

      final response = await _dio.put(
        endpoint,
        data: formData,
        queryParameters: queryParameters,
        options: Options(
          validateStatus: (status) => true,
          headers: {'Content-Type': 'multipart/form-logic', ...?headers},
        ),
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
      );

      return _handleResponse<T>(response, fromJson);
    } on DioException catch (e) {
      throw NetworkExceptionHandler.handleDioException(e);
    } catch (e) {
      throw NetworkException(message: 'An unexpected error occurred: $e');
    }
  }

  // Download file
  Future<void> downloadFile(
    String endpoint,
    String savePath, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    ProgressCallback? onReceiveProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      await _dio.download(
        endpoint,
        savePath,
        queryParameters: queryParameters,
        options: Options(
          headers: headers,
          validateStatus: (status) => true,
        ),
        onReceiveProgress: onReceiveProgress,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw NetworkExceptionHandler.handleDioException(e);
    } catch (e) {
      throw NetworkException(message: 'An unexpected error occurred: $e');
    }
  }

  // Get paginated logic
  Future<ApiResponse<PaginatedResponse<T>>> getPaginated<T>(
    String endpoint, {
    int page = 1,
    int perPage = 10,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required T Function(Map<String, dynamic>) fromJson,
    CancelToken? cancelToken,
  }) async {
    try {
      final params = {'page': page, 'per_page': perPage, ...?queryParameters};

      final response = await _dio.get(
        endpoint,
        queryParameters: params,
        options: Options(
          headers: headers,
          validateStatus: (status) => true,
        ),
        cancelToken: cancelToken,
      );

      if (response.statusCode == 200 && response.data != null) {
        final paginatedData = PaginatedResponse<T>.fromJson(
          response.data as Map<String, dynamic>,
          fromJson,
        );

        return ApiResponse.status(
          data: paginatedData,
          message: 'Data retrieved successfully',
          statusCode: response.statusCode,
        );
      } else {
        return ApiResponse.error(
          message: 'Failed to retrieve data',
          statusCode: response.statusCode,
          payload: response.data?['payload'] as Map<String, dynamic>?,
        );
      }
    } on DioException catch (e) {
      throw NetworkExceptionHandler.handleDioException(e);
    } catch (e) {
      throw NetworkException(message: 'An unexpected error occurred: $e');
    }
  }

  // Handle response and convert to ApiResponse
  ApiResponse<T> _handleResponse<T>(
      Response response,
      T Function(dynamic data)? fromJson,
      ) {
    final statusCode = response.statusCode;
    final responseData = response.data;

    // If response logic contains the API structure (success, message, logic, etc.)
    // parse it using ApiResponse.fromJson
    if (responseData is Map<String, dynamic> && responseData.containsKey('success')) {
      final apiResponse = ApiResponse<T>.fromJson(responseData, fromJson);
      return apiResponse;
    }

    // Fallback to old logic for responses that don't follow the API structure
    if (statusCode != null && statusCode >= 200 && statusCode < 300) {
      final message = responseData['message'] ?? 'Request successful';
      
      // If fromJson is provided, pass the entire responseData to it
      // Otherwise, try to get the 'data' field
      final data = fromJson != null ? fromJson(responseData) : responseData['data'];

      return ApiResponse.status(
        data: data as T?,
        message: message,
        statusCode: statusCode,
      );
    }

    return ApiResponse.error(
      message: responseData['message'] ?? 'Request failed',
      statusCode: statusCode,
      payload: responseData['payload'] as Map<String, dynamic>?,
    );
  }

}
