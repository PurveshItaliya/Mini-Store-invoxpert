import 'api_exceptions.dart';

/// Standard generic response wrapper for all network API calls.
class ApiResponse<T> {
  final bool isSuccess;
  final T? data;
  final String? message;
  final int? statusCode;
  final ApiException? error;

  const ApiResponse._({
    required this.isSuccess,
    this.data,
    this.message,
    this.statusCode,
    this.error,
  });

  /// Factory constructor for successful responses.
  factory ApiResponse.success({
    required T data,
    int? statusCode = 200,
    String? message,
  }) {
    return ApiResponse._(
      isSuccess: true,
      data: data,
      statusCode: statusCode,
      message: message,
    );
  }

  /// Factory constructor for failed responses.
  factory ApiResponse.failure({
    required ApiException error,
    int? statusCode,
  }) {
    return ApiResponse._(
      isSuccess: false,
      error: error,
      message: error.message,
      statusCode: statusCode ?? error.statusCode,
    );
  }

  /// Check if the response contains data.
  bool get hasData => data != null;

  /// Check if the response failed.
  bool get isFailure => !isSuccess;

  @override
  String toString() {
    return isSuccess
        ? 'ApiResponse.success(status: $statusCode, data: $data)'
        : 'ApiResponse.failure(status: $statusCode, error: ${error?.message})';
  }
}
