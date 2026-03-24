class ApiResponse<T> {
  final bool status;
  final String? message;
  final String? key;
  final T? data;
  final int? statusCode;
  final int? finishedSteps;
  final Map<String, dynamic>? errors;
  final Map<String, dynamic>? payload;
  final Map<String, dynamic>? paginate;

  ApiResponse({
    required this.status,
    this.key,
    this.message,
    this.data,
    this.statusCode,
    this.finishedSteps,
    this.errors,
    this.payload,
    this.paginate,
  });

  factory ApiResponse.status({
    T? data,
    String? message,
    int? statusCode,
    int? finishedSteps,
    String? key,
  }) {
    return ApiResponse<T>(
      status: true,
      key: key,
      data: data,
      message: message,
      statusCode: statusCode,
      finishedSteps: finishedSteps,
    );
  }

  factory ApiResponse.error({
    required String message,
    String ? key,
    Map<String, dynamic>? errors,
    int? statusCode,
    Map<String, dynamic>? payload,
  }) {
    return ApiResponse<T>(
      status: false,
      key: key,
      message: message,
      statusCode: statusCode,
      errors: errors,
      payload: payload,
    );
  }

  factory ApiResponse.fromJson(
      Map<String, dynamic> json,
      T Function(dynamic data)? fromJsonT,
      ) {
    return ApiResponse<T>(
      key: json['key'] as String?,
      status: json['success'] ?? false,
      message: json['message'] as String?,
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'] as T?,
      statusCode: json['code'] as int?,
      payload: json['payload'] as Map<String, dynamic>?,
      paginate: json['paginate'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': status,
      'key': key,
      'message': message,
      'data': data,
      'code': statusCode,
      'paginate': paginate,
    };
  }

  @override
  String toString() {
    return 'ApiResponse{status: $status, message: $message, data: $data, statusCode: $statusCode}';
  }
}

class PaginatedResponse<T> {
  final List<T> data;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final bool hasMorePages;

  PaginatedResponse({
    required this.data,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.hasMorePages,
  });

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    final dataList = json['data'] as List? ?? [];
    return PaginatedResponse<T>(
      data: dataList
          .map((item) => fromJsonT(item as Map<String, dynamic>))
          .toList(),
      currentPage: json['current_page'] as int? ?? 1,
      lastPage: json['last_page'] as int? ?? 1,
      perPage: json['per_page'] as int? ?? 10,
      total: json['total'] as int? ?? 0,
      hasMorePages: (json['current_page'] as int? ?? 1) <
          (json['last_page'] as int? ?? 1),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data,
      'current_page': currentPage,
      'last_page': lastPage,
      'per_page': perPage,
      'total': total,
      'has_more_pages': hasMorePages,
    };
  }
}
