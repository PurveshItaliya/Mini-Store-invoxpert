import 'dart:convert';
import 'dart:developer';
import 'package:dio/dio.dart';

/// A rich, structured debug logging interceptor for Dio.
///
/// Automatically formats requests, responses, execution times, and errors
/// with clean box-drawing characters for high terminal readability in debug mode.
class LoggingInterceptor extends Interceptor {
  /// Whether request and response logging is enabled.
  bool isEnabled;

  LoggingInterceptor({this.isEnabled = true});

  static const String _startKey = 'request_start_time';

  /// Key in [RequestOptions.extra] to suppress logging for a single request.
  static const String extraNoLog = 'no_log';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final bool isSuppressed = options.extra[extraNoLog] == true;
    if (isEnabled && !isSuppressed) {
      options.extra[_startKey] = DateTime.now().millisecondsSinceEpoch;

      final buffer = StringBuffer();
      buffer.writeln('');
      buffer.writeln('┌── [API REQUEST] ────────────────────────────────────────────────────────');
      buffer.writeln('│ Method:  ${options.method.toUpperCase()}');
      buffer.writeln('│ URL:     ${options.uri}');

      if (options.headers.isNotEmpty) {
        buffer.writeln('│ Headers: ${_formatHeaders(options.headers)}');
      }

      if (options.queryParameters.isNotEmpty) {
        buffer.writeln('│ Query:   ${_prettyJson(options.queryParameters)}');
      }

      if (options.data != null) {
        if (options.data is FormData) {
          final formData = options.data as FormData;
          buffer.writeln('│ FormData:');
          for (final field in formData.fields) {
            buffer.writeln('│   - ${field.key}: ${field.value}');
          }
          for (final file in formData.files) {
            buffer.writeln('│   - ${file.key}: ${file.value.filename} (${file.value.length} bytes)');
          }
        } else {
          buffer.writeln('│ Body:');
          buffer.writeln(_indentString(_prettyJson(options.data)));
        }
      }

      buffer.write('└── END [API REQUEST] ────────────────────────────────────────────────────');
      _printLog(buffer.toString());
    }

    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final bool isSuppressed =
        response.requestOptions.extra[extraNoLog] == true;
    if (isEnabled && !isSuppressed) {
      final startTime = response.requestOptions.extra[_startKey] as int?;
      final duration = startTime != null
          ? '${DateTime.now().millisecondsSinceEpoch - startTime} ms'
          : 'N/A';

      final buffer = StringBuffer();
      buffer.writeln('');
      buffer.writeln('┌── [API RESPONSE] ───────────────────────────────────────────────────────');
      buffer.writeln('│ Status:   ${response.statusCode} ${response.statusMessage ?? ''}');
      buffer.writeln('│ Method:   ${response.requestOptions.method.toUpperCase()}');
      buffer.writeln('│ URL:      ${response.requestOptions.uri}');
      buffer.writeln('│ Duration: $duration');

      if (response.data != null) {
        buffer.writeln('│ Body:');
        buffer.writeln(_indentString(_prettyJson(response.data)));
      }

      buffer.write('└── END [API RESPONSE] ───────────────────────────────────────────────────');
      _printLog(buffer.toString());
    }

    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final bool isSuppressed = err.requestOptions.extra[extraNoLog] == true;
    if (isEnabled && !isSuppressed) {
      final startTime = err.requestOptions.extra[_startKey] as int?;
      final duration = startTime != null
          ? '${DateTime.now().millisecondsSinceEpoch - startTime} ms'
          : 'N/A';

      final buffer = StringBuffer();
      buffer.writeln('');
      buffer.writeln('┌── [API ERROR] ──────────────────────────────────────────────────────────');
      buffer.writeln('│ Status:   ${err.response?.statusCode ?? 'No Status'}');
      buffer.writeln('│ Type:     ${err.type.name}');
      buffer.writeln('│ Method:   ${err.requestOptions.method.toUpperCase()}');
      buffer.writeln('│ URL:      ${err.requestOptions.uri}');
      buffer.writeln('│ Duration: $duration');
      buffer.writeln('│ Message:  ${err.message ?? 'Unknown error'}');

      if (err.response?.data != null) {
        buffer.writeln('│ Error Response:');
        buffer.writeln(_indentString(_prettyJson(err.response?.data)));
      }

      buffer.write('└── END [API ERROR] ──────────────────────────────────────────────────────');
      _printLog(buffer.toString());
    }

    super.onError(err, handler);
  }

  void _printLog(String message) {
    // ignore: avoid_print
    print(message);
    log(message);
  }

  String _formatHeaders(Map<String, dynamic> headers) {
    final sanitized = Map<String, dynamic>.from(headers);
    if (sanitized.containsKey('Authorization')) {
      final auth = sanitized['Authorization'].toString();
      if (auth.startsWith('Bearer ') && auth.length > 20) {
        sanitized['Authorization'] = '${auth.substring(0, 15)}... (truncated)';
      }
    }
    return jsonEncode(sanitized);
  }

  String _prettyJson(dynamic data) {
    if (data == null) return 'null';
    try {
      if (data is String) {
        final decoded = jsonDecode(data);
        return const JsonEncoder.withIndent('  ').convert(decoded);
      }
      return const JsonEncoder.withIndent('  ').convert(data);
    } catch (_) {
      return data.toString();
    }
  }

  String _indentString(String text) {
    return text.split('\n').map((line) => '│   $line').join('\n');
  }
}
