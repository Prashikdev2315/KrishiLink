import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'sensor_reading.dart';

// ─── Result type (Dart 2.x compatible) ───────────────────────────────────────

/// Discriminated union wrapper — no raw exceptions leak past this layer.
abstract class ApiResult<T> {
  const ApiResult();
}

class ApiSuccess<T> extends ApiResult<T> {
  final T data;
  const ApiSuccess(this.data);
}

class ApiError<T> extends ApiResult<T> {
  final String message;
  const ApiError(this.message);
}

// ─── Repository ───────────────────────────────────────────────────────────────

class SensorRepository {
  SensorRepository._();

  static const String _baseUrl = 'http://10.90.165.10:8000';
  static const Duration _timeout = Duration(seconds: 10);

  // Firebase RTDB (REST) config.
  static const String firebaseDatabaseUrl =
      'https://paddy-planter-default-rtdb.firebaseio.com';
  // TODO: Update this path to your RTDB node that holds the latest readings.
  static const String firebaseDefaultNodePath = 'sensor';

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Dio is configured once so timeout is enforced at the client level.
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: _timeout,
      sendTimeout: _timeout,
      receiveTimeout: _timeout,
      headers: _headers,
      validateStatus: (_) => true,
      responseType: ResponseType.json,
    ),
  );

  static final Dio _firebaseDio = Dio(
    BaseOptions(
      baseUrl: firebaseDatabaseUrl,
      connectTimeout: _timeout,
      sendTimeout: _timeout,
      receiveTimeout: _timeout,
      validateStatus: (_) => true,
      responseType: ResponseType.json,
    ),
  );

  /// Fetches live sensor data from GET /api/test/demo.
  /// Returns [ApiSuccess<SensorReading>] or [ApiError<SensorReading>] —
  /// never throws.
  static Future<ApiResult<SensorReading>> fetchDemo(
      {required String phase}) async {
    try {
      final response = await _dio.get('/api/test/demo');

      // ── Non-2xx status ───────────────────────────────────────────────────
      final statusCode = response.statusCode ?? 0;
      if (statusCode < 200 || statusCode >= 300) {
        final serverMsg = _extractServerMessage(response.data);
        return ApiError(
          'Server returned $statusCode'
          '${serverMsg.isNotEmpty ? ': $serverMsg' : ''}',
        );
      }

      // ── Parse JSON ───────────────────────────────────────────────────────
      try {
        final decoded = _decodeResponseBody(response.data);
        if (decoded is! Map<String, Object?>) {
          return const ApiError('Invalid response format');
        }
        final normalized = _normalizeDemoPayload(decoded, phase);
        if (!_hasAnyReading(normalized)) {
          return const ApiError('Invalid response format');
        }
        return ApiSuccess(SensorReading.fromJson(normalized));
      } on FormatException {
        return const ApiError('Invalid response format');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const ApiError('Request timed out');
      }

      final underlying = e.error;
      if (e.type == DioExceptionType.connectionError ||
          underlying is SocketException) {
        return const ApiError('Server unreachable');
      }

      return ApiError('Unexpected error: ${e.message ?? e.toString()}');
    } on TimeoutException {
      return const ApiError('Request timed out');
    } on SocketException {
      return const ApiError('Server unreachable');
    } on Exception catch (e) {
      return ApiError('Unexpected error: $e');
    }
  }

  /// Fetches sensor data from Firebase RTDB via REST and normalizes it into
  /// [SensorReading]. Set [nodePath] to the RTDB node containing the latest
  /// reading (for example: `esp_sample` or `readings/latest`).
  static Future<ApiResult<SensorReading>> fetchFromFirebase({
    String nodePath = firebaseDefaultNodePath,
    String? authToken,
    String phase = 'phase1',
  }) async {
    try {
      final normalizedPath = _normalizeFirebasePath(nodePath);
      final query = authToken != null && authToken.trim().isNotEmpty
          ? '?auth=${Uri.encodeComponent(authToken.trim())}'
          : '';
      final response = await _firebaseDio.get('/$normalizedPath.json$query');

      final statusCode = response.statusCode ?? 0;
      if (statusCode < 200 || statusCode >= 300) {
        return ApiError('Firebase returned $statusCode');
      }

      final decoded = _decodeResponseBody(response.data);
      if (decoded == null) {
        return const ApiError('No data at Firebase path');
      }

      if (decoded is Map<String, Object?>) {
        final record = _selectLatestRecord(decoded);
        final normalized = _normalizeFirebasePayload(record, phase);
        if (!_hasAnyReading(normalized)) {
          return const ApiError('Firebase payload missing sensor fields');
        }
        return ApiSuccess(SensorReading.fromJson(normalized));
      }

      return const ApiError('Unexpected Firebase payload format');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const ApiError('Firebase request timed out');
      }

      final underlying = e.error;
      if (e.type == DioExceptionType.connectionError ||
          underlying is SocketException) {
        return const ApiError('Firebase unreachable');
      }

      return ApiError('Firebase error: ${e.message ?? e.toString()}');
    } on TimeoutException {
      return const ApiError('Firebase request timed out');
    } on SocketException {
      return const ApiError('Firebase unreachable');
    } on Exception catch (e) {
      return ApiError('Firebase error: $e');
    }
  }

  static Object? _decodeResponseBody(Object? data) {
    if (data is Map<String, Object?>) return data;
    if (data is List) return data;
    if (data is String) return jsonDecode(data);
    if (data == null) return null;
    throw const FormatException('Unsupported response payload');
  }

  static Map<String, Object?> _normalizeDemoPayload(
    Map<String, Object?> root,
    String phase,
  ) {
    final phaseKey = phase == 'phase2' ? 'phase2' : 'phase1';

    final phaseBlock = _asMap(root[phaseKey]);
    final phaseSensor = _asMap(phaseBlock?['sensor_data']);

    final testInputs = _asMap(root['test_inputs']);
    final testPhase1 = _asMap(testInputs?['phase1']);
    final testPhase2 = _asMap(testInputs?['phase2']);

    final espSample = _asMap(root['esp_sample']);
    final rawSensor = _asMap(espSample?['raw_sensor_data']);

    final ecDs = _firstDouble([
      phaseSensor?['ec'],
      phaseSensor?['EC'],
      rawSensor?['ec'],
      rawSensor?['EC'],
      testPhase1?['ec'],
      root['ec'],
    ]);

    final ecUS = _firstDouble([
      phaseSensor?['EC_uS_cm'],
      rawSensor?['EC_uS_cm'],
      testPhase1?['EC_uS_cm'],
      root['EC_uS_cm'],
    ]);

    return {
      'nitrogen': _firstDouble([
        phaseSensor?['nitrogen'],
        phaseSensor?['N'],
        rawSensor?['nitrogen'],
        rawSensor?['N'],
        testPhase1?['nitrogen'],
        testPhase1?['N'],
        root['nitrogen'],
      ]),
      'phosphorus': _firstDouble([
        phaseSensor?['phosphorus'],
        phaseSensor?['P'],
        rawSensor?['phosphorus'],
        rawSensor?['P'],
        testPhase1?['phosphorus'],
        testPhase1?['P'],
        root['phosphorus'],
      ]),
      'potassium': _firstDouble([
        phaseSensor?['potassium'],
        phaseSensor?['K'],
        rawSensor?['potassium'],
        rawSensor?['K'],
        testPhase1?['potassium'],
        testPhase1?['K'],
        root['potassium'],
      ]),
      'ph': _firstDouble([
        phaseSensor?['ph'],
        phaseSensor?['pH'],
        rawSensor?['ph'],
        rawSensor?['pH'],
        testPhase1?['ph'],
        root['ph'],
      ]),
      // Backend may send EC in either dS/m (`ec`) or µS/cm (`EC_uS_cm`).
      'ec': ecDs ?? (ecUS != null ? ecUS / 1000.0 : null),
      'water_depth': _firstDouble([
        phaseSensor?['water_depth'],
        rawSensor?['water_depth'],
        testPhase2?['water_depth'],
        root['water_depth'],
        // Phase 2 currently uses ORP as a temporary proxy value in the app.
        phaseSensor?['ORP_mV'],
        rawSensor?['ORP_mV'],
        testPhase2?['ORP_mV'],
      ]),
      'phase': phaseBlock?['phase']?.toString() ?? phaseKey,
      'device_id': _firstString([
        espSample?['device_id'],
        phaseBlock?['device_id'],
        root['device_id'],
      ]),
      'timestamp': _firstString([
        espSample?['timestamp'],
        phaseBlock?['timestamp'],
        root['timestamp'],
      ]),
    };
  }

  static Map<String, Object?> _normalizeFirebasePayload(
    Map<String, Object?> root,
    String phase,
  ) {
    final sensor = _asMap(root['sensor']) ?? root;
    final npk = _asMap(sensor['npk']);
    final ecBlock = _asMap(sensor['ec']);

    final isPhase2 = phase == 'phase2';

    final nitrogen = _firstDouble([
      npk?['n'],
      sensor['n'],
      sensor['N'],
    ]);
    final phosphorus = _firstDouble([
      npk?['p'],
      sensor['p'],
      sensor['P'],
    ]);
    final potassium = _firstDouble([
      npk?['k'],
      sensor['k'],
      sensor['K'],
    ]);

    final ecDs = _firstDouble([
      ecBlock?['ec'],
      sensor['ec'],
      sensor['EC'],
    ]);

    final ph = _firstDouble([
      sensor['ph'],
      sensor['pH'],
    ]);

    final orp = _firstDouble([
      sensor['orp'],
      sensor['ORP_mV'],
    ]);

    return {
      'nitrogen': isPhase2 ? null : nitrogen,
      'phosphorus': isPhase2 ? null : phosphorus,
      'potassium': isPhase2 ? null : potassium,
      'ph': isPhase2 ? null : ph,
      'ec': isPhase2 ? null : ecDs,
      'water_depth': isPhase2 ? orp : null,
      'phase': phase,
      'device_id': _firstString([
        root['device_id'],
        sensor['device_id'],
      ]),
      'timestamp': _firstString([
        root['timestamp'],
        root['ts'],
      ]),
    };
  }

  static String _normalizeFirebasePath(String path) {
    final trimmed = path.trim();
    if (trimmed.isEmpty) return firebaseDefaultNodePath;
    return trimmed.replaceFirst(RegExp(r'^/+'), '');
  }

  static Map<String, Object?> _selectLatestRecord(Map<String, Object?> root) {
    // If root already looks like a sensor object, return it as-is.
    if (_hasAnyReading(root) || root.containsKey('sensor_data')) {
      return root;
    }

    // If root is a map of push IDs, pick the latest by timestamp/ts if present.
    Map<String, Object?>? latest;
    DateTime? latestTime;
    root.forEach((_, value) {
      if (value is! Map) return;
      final record = _asMap(value);
      if (record == null) return;
      final tsRaw = record['timestamp'] ?? record['ts'];
      final ts = tsRaw?.toString();
      if (ts == null || ts.isEmpty) return;
      final parsed = DateTime.tryParse(ts);
      if (parsed == null) return;
      if (latestTime == null || parsed.isAfter(latestTime!)) {
        latestTime = parsed;
        latest = record;
      }
    });

    return latest ?? root;
  }

  static Map<String, Object?>? _asMap(Object? value) {
    if (value is Map<String, Object?>) return value;
    if (value is Map) {
      return value.map(
        (key, val) => MapEntry(key.toString(), val),
      );
    }
    return null;
  }

  static double? _firstDouble(List<Object?> values) {
    for (final value in values) {
      if (value == null) continue;
      if (value is num) return value.toDouble();
      final parsed = double.tryParse(value.toString());
      if (parsed != null) return parsed;
    }
    return null;
  }

  static String? _firstString(List<Object?> values) {
    for (final value in values) {
      if (value == null) continue;
      final text = value.toString();
      if (text.isNotEmpty) return text;
    }
    return null;
  }

  static bool _hasAnyReading(Map<String, Object?> json) {
    return json['nitrogen'] != null ||
        json['phosphorus'] != null ||
        json['potassium'] != null ||
        json['ph'] != null ||
        json['ec'] != null ||
        json['water_depth'] != null;
  }

  static String _extractServerMessage(Object? data) {
    if (data is Map<String, Object?>) {
      final message = data['message'] ?? data['error'];
      return message?.toString() ?? '';
    }
    if (data is String) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map<String, Object?>) {
          final message = decoded['message'] ?? decoded['error'];
          return message?.toString() ?? data;
        }
      } catch (_) {
        return data;
      }
      return data;
    }
    return '';
  }
}
