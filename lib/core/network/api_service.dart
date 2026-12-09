import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;
import 'package:mini_store_application/core/constants/api_endpoints.dart';
import 'api_exceptions.dart';
import 'api_response.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/logging_interceptor.dart';

/// Central API Service for handling all HTTP networking operations.
///
/// Built on top of [Dio] and registered as a [GetxService].
/// Provides full debug logging, token management, error mapping, and standardized [ApiResponse].
class ApiService extends GetxService {
  late final Dio _dio;
  late final AuthInterceptor _authInterceptor;
  late final LoggingInterceptor _loggingInterceptor;

  /// Expose the underlying Dio client if raw access is needed.
  Dio get client => _dio;

  /// Initialize Dio client with base configurations and interceptors.
  Future<ApiService> init({
    String? customBaseUrl,
    bool enableLogging = false,
  }) async {
    _authInterceptor = AuthInterceptor();
    _loggingInterceptor = LoggingInterceptor(isEnabled: enableLogging);

    final baseOptions = BaseOptions(
      baseUrl: customBaseUrl ?? ApiEndpoints.baseUrl,
      connectTimeout: ApiEndpoints.connectTimeout,
      receiveTimeout: ApiEndpoints.receiveTimeout,
      sendTimeout: ApiEndpoints.sendTimeout,
      responseType: ResponseType.json,
      headers: {
        'Accept': 'application/json',
      },
    );

    _dio = Dio(baseOptions);

    // Register interceptors (Auth first, then Logging)
    _dio.interceptors.addAll([
      _authInterceptor,
      _loggingInterceptor,
    ]);

    return this;
  }

  // ── Authentication Helpers ──────────────────────────────────────────

  /// Set the bearer token for subsequent authenticated API requests.
  void setAuthToken(String token) {
    _authInterceptor.setToken(token);
  }

  /// Clear the bearer token (e.g., on user logout).
  void clearAuthToken() {
    _authInterceptor.clearToken();
  }

  /// Check whether an auth token is currently set.
  bool get isAuthenticated => _authInterceptor.hasToken;

  /// Toggle API request/response debug logging at runtime.
  void setLoggingEnabled(bool enabled) {
    _loggingInterceptor.isEnabled = enabled;
  }

  /// Check whether API debug logging is currently enabled.
  bool get isLoggingEnabled => _loggingInterceptor.isEnabled;

  // ── Core HTTP Methods ───────────────────────────────────────────────

  Options _mergeOptions(Options? options, bool enableLogging) {
    if (enableLogging) return options ?? Options();
    final currentExtra = options?.extra ?? <String, dynamic>{};
    return (options ?? Options()).copyWith(
      extra: {
        ...currentExtra,
        LoggingInterceptor.extraNoLog: true,
      },
    );
  }

  /// Execute a HTTP GET request.
  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool enableLogging = false,
  }) async {
    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParameters,
        options: _mergeOptions(options, enableLogging),
        cancelToken: cancelToken,
      );
      return ApiResponse.success(
        data: response.data as T,
        statusCode: response.statusCode,
        message: response.statusMessage,
      );
    } on DioException catch (e) {
      return ApiResponse.failure(
        error: ApiException.fromDioException(e),
      );
    } catch (e) {
      return ApiResponse.failure(
        error: ApiException(message: e.toString()),
      );
    }
  }

  /// Execute a HTTP POST request.
  Future<ApiResponse<T>> post<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool enableLogging = false,
  }) async {
    try {
      final response = await _dio.post(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, enableLogging),
        cancelToken: cancelToken,
      );
      return ApiResponse.success(
        data: response.data as T,
        statusCode: response.statusCode,
        message: response.statusMessage,
      );
    } on DioException catch (e) {
      return ApiResponse.failure(
        error: ApiException.fromDioException(e),
      );
    } catch (e) {
      return ApiResponse.failure(
        error: ApiException(message: e.toString()),
      );
    }
  }

  /// Execute a HTTP PUT request.
  Future<ApiResponse<T>> put<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool enableLogging = false,
  }) async {
    try {
      final response = await _dio.put(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, enableLogging),
        cancelToken: cancelToken,
      );
      return ApiResponse.success(
        data: response.data as T,
        statusCode: response.statusCode,
        message: response.statusMessage,
      );
    } on DioException catch (e) {
      return ApiResponse.failure(
        error: ApiException.fromDioException(e),
      );
    } catch (e) {
      return ApiResponse.failure(
        error: ApiException(message: e.toString()),
      );
    }
  }

  /// Execute a HTTP DELETE request.
  Future<ApiResponse<T>> delete<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool enableLogging = false,
  }) async {
    try {
      final response = await _dio.delete(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, enableLogging),
        cancelToken: cancelToken,
      );
      return ApiResponse.success(
        data: response.data as T,
        statusCode: response.statusCode,
        message: response.statusMessage,
      );
    } on DioException catch (e) {
      return ApiResponse.failure(
        error: ApiException.fromDioException(e),
      );
    } catch (e) {
      return ApiResponse.failure(
        error: ApiException(message: e.toString()),
      );
    }
  }

  /// Execute a HTTP PATCH request.
  Future<ApiResponse<T>> patch<T>(
    String endpoint, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    bool enableLogging = false,
  }) async {
    try {
      final response = await _dio.patch(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, enableLogging),
        cancelToken: cancelToken,
      );
      return ApiResponse.success(
        data: response.data as T,
        statusCode: response.statusCode,
        message: response.statusMessage,
      );
    } on DioException catch (e) {
      return ApiResponse.failure(
        error: ApiException.fromDioException(e),
      );
    } catch (e) {
      return ApiResponse.failure(
        error: ApiException(message: e.toString()),
      );
    }
  }

  /// Upload file(s) via Multipart FormData with upload progress tracking.
  Future<ApiResponse<T>> upload<T>(
    String endpoint, {
    required FormData formData,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
    bool enableLogging = false,
  }) async {
    try {
      final response = await _dio.post(
        endpoint,
        data: formData,
        onSendProgress: onSendProgress,
        options: _mergeOptions(null, enableLogging),
        cancelToken: cancelToken,
      );
      return ApiResponse.success(
        data: response.data as T,
        statusCode: response.statusCode,
        message: response.statusMessage,
      );
    } on DioException catch (e) {
      return ApiResponse.failure(
        error: ApiException.fromDioException(e),
      );
    } catch (e) {
      return ApiResponse.failure(
        error: ApiException(message: e.toString()),
      );
    }
  }

  /// Download a file to [savePath] with download progress tracking.
  Future<bool> download(
    String urlPath,
    String savePath, {
    ProgressCallback? onReceiveProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.download(
        urlPath,
        savePath,
        onReceiveProgress: onReceiveProgress,
        cancelToken: cancelToken,
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
