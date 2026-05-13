import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'soil_health_model.dart';

class ApiService {
  ApiService._();

  static const String baseUrl = 'http://10.90.165.10:8000';
  static const Duration _timeout = Duration(seconds: 20);

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Future<Map<String, dynamic>> _get(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    try {
      final res = await http.get(uri, headers: _headers).timeout(_timeout);
      return _decode(res);
    } on SocketException {
      throw Exception('Cannot connect to $baseUrl');
    } catch (e) {
      throw Exception('GET $path failed: $e');
    }
  }

  static Future<Map<String, dynamic>> _post(
      String path,
      Map<String, dynamic> body,
      ) async {
    final uri = Uri.parse('$baseUrl$path');
    try {
      final res = await http
          .post(uri, headers: _headers, body: jsonEncode(body))
          .timeout(_timeout);
      return _decode(res);
    } on SocketException {
      throw Exception('Cannot connect to $baseUrl');
    } catch (e) {
      throw Exception('POST $path failed: $e');
    }
  }

  static Map<String, dynamic> _decode(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('API ${res.statusCode}: ${res.body}');
    }
    if (res.body.trim().isEmpty) return {'ok': true};

    final parsed = jsonDecode(res.body);
    if (parsed is Map<String, dynamic>) return parsed;
    if (parsed is List) return {'items': parsed};
    return {'data': parsed};
  }

  // 1) GET /health
  static Future<Map<String, dynamic>> healthCheck() => _get('/health');

  // 2) GET /api/esp/sample
  static Future<Map<String, dynamic>> espSample() => _get('/api/esp/sample');

  // 3) POST /api/esp/ingest
  static Future<Map<String, dynamic>> espIngest(Map<String, dynamic> payload) =>
      _post('/api/esp/ingest', payload);

  // 4) GET /api/esp/latest
  static Future<Map<String, dynamic>> espLatest() => _get('/api/esp/latest');

  // 5) GET /api/esp/history?limit=20
  static Future<Map<String, dynamic>> espHistory({int limit = 20}) =>
      _get('/api/esp/history?limit=$limit');

  // 6) POST /api/esp/phase1
  static Future<Map<String, dynamic>> phase1Data({
    required double n,
    required double p,
    required double k,
    required double ph,
    required double ecUSCm,
    String? deviceId,
    String? timestamp,
    String modelName = 'llama-3.1-8b-instant',
  }) {
    final body = <String, dynamic>{
      'N': _clamp(n, 0, 100),
      'P': _clamp(p, 0, 70),
      'K': _clamp(k, 0, 55),
      'ph': _clamp(ph, 3.5, 9.0),
      'EC_uS_cm': _clamp(ecUSCm, 0, 3500),
      'model_name': modelName,
    };
    if (deviceId != null && deviceId.trim().isNotEmpty) {
      body['device_id'] = deviceId.trim();
    }
    if (timestamp != null && timestamp.trim().isNotEmpty) {
      body['timestamp'] = timestamp.trim();
    }
    return _post('/api/esp/phase1', body);
  }

  // 7) POST /api/esp/phase2
  static Future<Map<String, dynamic>> phase2Data({
    required double orpMv,
    String? deviceId,
    String? timestamp,
    String modelName = 'llama-3.1-8b-instant',
  }) {
    final body = <String, dynamic>{
      'ORP_mV': _clamp(orpMv, -350, 350),
      'model_name': modelName,
    };
    if (deviceId != null && deviceId.trim().isNotEmpty) {
      body['device_id'] = deviceId.trim();
    }
    if (timestamp != null && timestamp.trim().isNotEmpty) {
      body['timestamp'] = timestamp.trim();
    }
    return _post('/api/esp/phase2', body);
  }

  // 8) POST /api/phase1/start
  static Future<Map<String, dynamic>> phase1Start({
    required double n,
    required double p,
    required double k,
    required double ph,
    required double ecUSCm,
    String? deviceId,
    String? timestamp,
    String modelName = 'llama-3.1-8b-instant',
  }) {
    final body = <String, dynamic>{
      'N': _clamp(n, 0, 100),
      'P': _clamp(p, 0, 70),
      'K': _clamp(k, 0, 55),
      'ph': _clamp(ph, 3.5, 9.0),
      'EC_uS_cm': _clamp(ecUSCm, 0, 3500),
      'model_name': modelName,
    };
    if (deviceId != null && deviceId.trim().isNotEmpty) {
      body['device_id'] = deviceId.trim();
    }
    if (timestamp != null && timestamp.trim().isNotEmpty) {
      body['timestamp'] = timestamp.trim();
    }
    return _post('/api/phase1/start', body);
  }

  // 9) POST /api/phase2/start
  static Future<Map<String, dynamic>> phase2Start({
    required double orpMv,
    String? deviceId,
    String? timestamp,
    String modelName = 'llama-3.1-8b-instant',
  }) {
    final body = <String, dynamic>{
      'ORP_mV': _clamp(orpMv, -350, 350),
      'model_name': modelName,
    };
    if (deviceId != null && deviceId.trim().isNotEmpty) {
      body['device_id'] = deviceId.trim();
    }
    if (timestamp != null && timestamp.trim().isNotEmpty) {
      body['timestamp'] = timestamp.trim();
    }
    return _post('/api/phase2/start', body);
  }

  // 10) GET /api/chat/history/{session_id}
  static Future<Map<String, dynamic>> chatHistory(String sessionId) =>
      _get('/api/chat/history/$sessionId');

  // 11) POST /api/chat/followup
  static Future<Map<String, dynamic>> chatFollowup({
    required String sessionId,
    required String message,
  }) =>
      _post('/api/chat/followup', {
        'session_id': sessionId,
        'message': message,
      });


  // 12) GET /api/alerts
  // Backend should return a list in one of: {alerts: []}, {items: []}, {data: []}
  static Future<Map<String, dynamic>> alerts() => _get('/api/alerts');

  // ── Mock data (ESP32 integration pending) ─────────────────────────────────

  /// Returns the dummy sensor payload.
  /// Replace this method body with a real API call when ESP32 is ready.
  static SoilHealthModel getMockData() {
    return SoilHealthModel.fromJson(const {
      'nitrogen': 78,
      'phosphorus': 65,
      'potassium': 70,
      'ph': 6.5,
      'ec': 1.2,
      'water_depth': 12.5,
      'phase': 'phase1',
    });
  }

  static double _clamp(double value, double min, double max) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }
}