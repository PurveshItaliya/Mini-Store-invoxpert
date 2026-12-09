import 'dart:convert';
import 'package:dio/dio.dart';

/// Exception thrown when an API request fails.
/// Converts raw [DioException] into readable, user-friendly exception models.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;
  final DioExceptionType? type;

  const ApiException({
    required this.message,
    this.statusCode,
    this.data,
    this.type,
  });

  factory ApiException.fromDioException(DioException dioException) {
    switch (dioException.type) {
      case DioExceptionType.connectionTimeout:
        return ApiException(
          message: dioException.message?.isNotEmpty == true
              ? dioException.message!
              : 'Connection timed out. Please check your internet connection.',
          type: dioException.type,
        );

      case DioExceptionType.sendTimeout:
        return ApiException(
          message: dioException.message?.isNotEmpty == true
              ? dioException.message!
              : 'Request timed out while sending data to the server.',
          type: dioException.type,
        );

      case DioExceptionType.receiveTimeout:
        return ApiException(
          message: dioException.message?.isNotEmpty == true
              ? dioException.message!
              : 'Server took too long to respond. Please try again later.',
          type: dioException.type,
        );

      case DioExceptionType.badCertificate:
        return ApiException(
          message: 'Security certificate validation failed.',
          type: dioException.type,
        );

      case DioExceptionType.badResponse:
        final statusCode = dioException.response?.statusCode;
        final responseData = dioException.response?.data;
        final serverMessage = _extractServerMessage(responseData);

        switch (statusCode) {
          case 400:
            return ApiException(
              message: serverMessage ?? 'Bad request. Please check input parameters.',
              statusCode: statusCode,
              data: responseData,
              type: dioException.type,
            );
          case 401:
            return ApiException(
              message: serverMessage ?? 'Unauthorized access. Please login again.',
              statusCode: statusCode,
              data: responseData,
              type: dioException.type,
            );
          case 403:
            return ApiException(
              message: serverMessage ?? 'Access forbidden. You do not have permission.',
              statusCode: statusCode,
              data: responseData,
              type: dioException.type,
            );
          case 404:
            return ApiException(
              message: serverMessage ?? 'Requested resource was not found.',
              statusCode: statusCode,
              data: responseData,
              type: dioException.type,
            );
          case 409:
            return ApiException(
              message: serverMessage ?? 'Conflict occurred. Record may already exist.',
              statusCode: statusCode,
              data: responseData,
              type: dioException.type,
            );
          case 422:
            return ApiException(
              message: serverMessage ?? 'Validation failed. Please verify input fields.',
              statusCode: statusCode,
              data: responseData,
              type: dioException.type,
            );
          case 500:
          case 502:
          case 503:
            return ApiException(
              message: serverMessage ?? 'Server error. Please try again later.',
              statusCode: statusCode,
              data: responseData,
              type: dioException.type,
            );
          default:
            return ApiException(
              message: serverMessage ?? 'Received unexpected status: $statusCode',
              statusCode: statusCode,
              data: responseData,
              type: dioException.type,
            );
        }

      case DioExceptionType.cancel:
        return ApiException(
          message: 'Request was cancelled.',
          type: dioException.type,
        );

      case DioExceptionType.connectionError:
        return ApiException(
          message: 'No internet connection. Please verify your network.',
          type: dioException.type,
        );

      case DioExceptionType.unknown:
      default:
        return ApiException(
          message: dioException.message ?? 'An unexpected network error occurred.',
          type: dioException.type,
        );
    }
  }

  static String? _extractServerMessage(dynamic data) {
    if (data == null) return null;
    if (data is String) {
      final trimmed = data.trim();
      if (trimmed.startsWith('{') && trimmed.endsWith('}')) {
        try {
          final decoded = jsonDecode(trimmed);
          if (decoded is Map) data = decoded;
        } catch (_) {}
      } else {
        return trimmed.isNotEmpty ? trimmed : null;
      }
    }
    if (data is Map) {
      if (data['Message'] != null && data['Message'].toString().trim().isNotEmpty) {
        return data['Message'].toString().trim();
      }
      if (data['message'] != null && data['message'].toString().trim().isNotEmpty) {
        return data['message'].toString().trim();
      }
      if (data['data'] != null && data['data'] is String && (data['data'] as String).trim().isNotEmpty) {
        return data['data'].toString().trim();
      }
      if (data['Error'] != null && data['Error'].toString().trim().isNotEmpty) {
        return data['Error'].toString().trim();
      }
      if (data['error'] != null && data['error'].toString().trim().isNotEmpty) {
        return data['error'].toString().trim();
      }
      if (data['errors'] != null && data['errors'] is List && (data['errors'] as List).isNotEmpty) {
        return (data['errors'] as List).first.toString().trim();
      }
    }
    return null;
  }

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}
