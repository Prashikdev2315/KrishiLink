import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class ApiDebugResponse {
  final int? statusCode;
  final int responseTimeMs;
  final Object? jsonBody;
  final String prettyBody;
  final String? errorMessage;

  const ApiDebugResponse({
    required this.statusCode,
    required this.responseTimeMs,
    required this.jsonBody,
    required this.prettyBody,
    required this.errorMessage,
  });

  bool get hasValidJson => jsonBody != null;
}

class ApiDebugService {
  final String baseUrl;
  final Duration timeout;

  const ApiDebugService({
    this.baseUrl = 'http://10.90.165.10:8000',
    this.timeout = const Duration(seconds: 10),
  });

  Future<ApiDebugResponse> fetchHealth() => _get('/health');

  Future<ApiDebugResponse> fetchDemo() => _get('/api/test/demo');

  Future<ApiDebugResponse> fetchLatestEsp() => _get('/api/esp/latest');

  Future<ApiDebugResponse> _get(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    final watch = Stopwatch()..start();

    try {
      final response = await http.get(uri,
          headers: const {'Accept': 'application/json'}).timeout(timeout);
      watch.stop();

      Object? parsed;
      String? parseError;
      final body = response.body.trim();

      if (body.isNotEmpty) {
        try {
          parsed = jsonDecode(body);
        } on FormatException {
          parseError = 'Invalid response format';
        }
      }

      return ApiDebugResponse(
        statusCode: response.statusCode,
        responseTimeMs: watch.elapsedMilliseconds,
        jsonBody: parsed,
        prettyBody: _toPrettyBody(parsed, fallbackRaw: body),
        errorMessage: parseError,
      );
    } on TimeoutException {
      watch.stop();
      return ApiDebugResponse(
        statusCode: null,
        responseTimeMs: watch.elapsedMilliseconds,
        jsonBody: null,
        prettyBody: '',
        errorMessage: 'Request timed out',
      );
    } on SocketException {
      watch.stop();
      return ApiDebugResponse(
        statusCode: null,
        responseTimeMs: watch.elapsedMilliseconds,
        jsonBody: null,
        prettyBody: '',
        errorMessage: 'Server unreachable',
      );
    } catch (e) {
      watch.stop();
      return ApiDebugResponse(
        statusCode: null,
        responseTimeMs: watch.elapsedMilliseconds,
        jsonBody: null,
        prettyBody: '',
        errorMessage: 'Request failed: $e',
      );
    }
  }

  String _toPrettyBody(Object? parsed, {required String fallbackRaw}) {
    if (parsed == null) {
      return fallbackRaw.isEmpty ? '(empty body)' : fallbackRaw;
    }

    const encoder = JsonEncoder.withIndent('  ');
    try {
      return encoder.convert(parsed);
    } catch (_) {
      return fallbackRaw.isEmpty ? '(unprintable body)' : fallbackRaw;
    }
  }
}
