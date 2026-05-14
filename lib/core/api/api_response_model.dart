class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;
  final String? code;
  final ApiPagination? meta;
  final bool? requiresOTP;

  const ApiResponse({
    required this.success,
    this.message,
    this.data,
    this.code,
    this.meta,
    this.requiresOTP,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic) fromJson,
  ) {
    return ApiResponse<T>(
      success: json['success'] as bool,
      message: json['message'] as String?,
      code: json['code'] as String?,
      requiresOTP: json['requiresOTP'] as bool?,
      data: json['data'] != null
          ? fromJson(json['data'])
          : json['errors '] != null
              ? fromJson(json['errors'])
              : null,
      meta: json['meta'] != null
          ? json['meta'] is! List
              ? ApiPagination.fromMap(json['meta'])
              : null
          : null,
    );
  }

  /// Creates an error response
  factory ApiResponse.error({
    required String message,
    String? code = 'not_found',
  }) {
    return ApiResponse(
      success: false,
      message: message,
      code: code,
    );
  }

  /// Creates a success response
  factory ApiResponse.success({
    T? data,
    String? message,
    ApiPagination? meta,
    bool? requiresOTP,
  }) {
    return ApiResponse(
      success: true,
      data: data,
      message: message,
      meta: meta,
      requiresOTP: requiresOTP,
    );
  }
}

class ApiPagination {
  final int total;
  final int perPage;
  final int currentPage;
  final int lastPage;

  const ApiPagination({
    required this.total,
    required this.perPage,
    required this.currentPage,
    required this.lastPage,
  });

  factory ApiPagination.fromMap(Map<String, dynamic> map) {
    // Handle both API formats: OpenAPI format (page, limit, total) and legacy format
    final total = map['total'] as int? ?? map['totalItems'] as int? ?? 0;
    final perPage = map['limit'] as int? ?? map['itemsPerPage'] as int? ?? 0;
    final currentPage = map['page'] as int? ?? map['currentPage'] as int? ?? 1;

    // Calculate lastPage if not provided
    final lastPage = map['lastPage'] as int? ??
        (perPage > 0 ? ((total / perPage).ceil()) : 1);

    return ApiPagination(
      total: total,
      perPage: perPage,
      currentPage: currentPage,
      lastPage: lastPage,
    );
  }
}
