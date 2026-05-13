/// Strongly-typed model for GET /api/test/demo response.
/// All fields nullable — the endpoint may omit any field without crashing the app.
class SensorReading {
  final double? nitrogen;
  final double? phosphorus;
  final double? potassium;
  final double? ph;
  final double? ec;
  final double? waterDepth;
  final String? phase;
  final String? deviceId;
  final String? timestamp;

  const SensorReading({
    this.nitrogen,
    this.phosphorus,
    this.potassium,
    this.ph,
    this.ec,
    this.waterDepth,
    this.phase,
    this.deviceId,
    this.timestamp,
  });

  factory SensorReading.fromJson(Map<String, Object?> json) {
    return SensorReading(
      nitrogen: _parseDouble(json['nitrogen']),
      phosphorus: _parseDouble(json['phosphorus']),
      potassium: _parseDouble(json['potassium']),
      ph: _parseDouble(json['ph']),
      ec: _parseDouble(json['ec']),
      waterDepth: _parseDouble(json['water_depth']),
      phase: json['phase']?.toString(),
      deviceId: json['device_id']?.toString(),
      timestamp: json['timestamp']?.toString(),
    );
  }

  static double? _parseDouble(Object? v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }

  /// Falls back to 0.0 for fields missing from the response so the rest of
  /// the app (SoilHealthModel) still works correctly.
  double get safeNitrogen => nitrogen ?? 0.0;
  double get safePhosphorus => phosphorus ?? 0.0;
  double get safePotassium => potassium ?? 0.0;
  /// pH is clamped to the chemically valid range [0, 14].
  /// The ESP32 can occasionally send raw ADC-derived values outside this range
  /// (e.g. 20.88) when the sensor is uncalibrated — we guard here so the
  /// backend API (which enforces ph ≤ 9) never receives an invalid value.
  double get safePh {
    final raw = ph ?? 7.0;
    return raw.clamp(0.0, 14.0);
  }
  double get safeEc => ec ?? 0.0;
  double get safeWaterDepth => waterDepth ?? 0.0;
  String get safePhase => phase ?? 'phase1';
}
