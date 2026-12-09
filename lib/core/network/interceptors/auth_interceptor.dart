import 'package:dio/dio.dart';

/// Interceptor that attaches authorization tokens and base headers to every request.
class AuthInterceptor extends Interceptor {
  String? _authToken;

  /// Set the active authorization bearer token.
  void setToken(String token) {
    _authToken = token;
  }

  /// Clear the active authorization token (e.g. on logout).
  void clearToken() {
    _authToken = null;
  }

  /// Whether a token is currently set.
  bool get hasToken {
    if (_authToken != null && _authToken!.isNotEmpty) return true;
    // if (Get.isRegistered<StorageService>()) {
    //   final t = StorageService.to.token;
    //   return t != null && t.isNotEmpty;
    // }
    return false;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add default headers
    options.headers['Accept'] = 'application/json';
    if (!options.headers.containsKey('Content-Type') && options.data is! FormData) {
      options.headers['Content-Type'] = 'application/json';
    }

    // Attach Bearer token if available and not already specified
    String? token = _authToken;
    if (token == null || token.isEmpty) {
      // if (Get.isRegistered<StorageService>()) {
      //   token = StorageService.to.token;
      // }
    }

    if (token != null && token.isNotEmpty && !options.headers.containsKey('Authorization')) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    super.onRequest(options, handler);
  }
}
