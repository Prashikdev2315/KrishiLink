/// SoilHealthModel — single source of truth for all sensor readings
/// AND server-computed recommendations.
/// UI reads from this model via SoilHealthState; only the service layer writes to it.
class SoilHealthModel {
  // ── Raw sensor readings ───────────────────────────────────────────────────

  /// Nitrogen in ppm
  final double nitrogen;

  /// Phosphorus in ppm
  final double phosphorus;

  /// Potassium in ppm
  final double potassium;

  /// Soil pH (0–14)
  final double ph;

  /// Electrical Conductivity in dS/m
  final double ec;

  /// Water depth in cm (Phase 2 only; 0 when not applicable)
  final double waterDepth;

  /// Active monitoring phase: "phase1" | "phase2"
  final String phase;

  // ── Server-computed fertiliser recommendations (Phase 1) ─────────────────
  // All come from /api/phase1/start → recommended_outputs. Null = not yet fetched.

  final double? serverUreaKgPerAcre;
  final double? serverDapKgPerAcre;
  final double? serverMopKgPerAcre;
  final double? serverLimeKgPerAcre;
  final double? serverGypsumKgPerAcre;
  final double? serverLowEcBoostKg;
  final double? serverWaterRequiredLiters;

  // ── Server-computed Phase 2 recommendation ───────────────────────────────
  // From /api/phase2/start → recommended_outputs.

  final double? serverOrpFloodWaterLiters;
  final String? serverLlmRecommendation;

  // ── Metadata from API ────────────────────────────────────────────────────
  final String? deviceId;
  final String? timestamp;

  const SoilHealthModel({
    required this.nitrogen,
    required this.phosphorus,
    required this.potassium,
    required this.ph,
    required this.ec,
    required this.waterDepth,
    required this.phase,
    this.serverUreaKgPerAcre,
    this.serverDapKgPerAcre,
    this.serverMopKgPerAcre,
    this.serverLimeKgPerAcre,
    this.serverGypsumKgPerAcre,
    this.serverLowEcBoostKg,
    this.serverWaterRequiredLiters,
    this.serverOrpFloodWaterLiters,
    this.serverLlmRecommendation,
    this.deviceId,
    this.timestamp,
  });

  // ── Factories ──────────────────────────────────────────────────────────────

  /// Constructs model from raw sensor JSON (ESP32 or /api/test/demo response).
  /// Server recommendations are not available at this stage — call copyWithRecommendations().
  factory SoilHealthModel.fromJson(Map<String, dynamic> json) {
    return SoilHealthModel(
      nitrogen: _toDouble(json['nitrogen']),
      phosphorus: _toDouble(json['phosphorus']),
      potassium: _toDouble(json['potassium']),
      ph: _toDouble(json['ph']),
      ec: _toDouble(json['ec']),
      waterDepth: _toDouble(json['water_depth']),
      phase: (json['phase'] ?? 'phase1').toString(),
      deviceId: json['device_id']?.toString(),
      timestamp: json['timestamp']?.toString(),
    );
  }

  /// Attaches server-computed Phase 1 recommendations from /api/phase1/start.
  SoilHealthModel withPhase1Recommendations(
    Map<String, dynamic> recommended, {
    String? llmRecommendation,
  }) {
    return SoilHealthModel(
      nitrogen: nitrogen,
      phosphorus: phosphorus,
      potassium: potassium,
      ph: ph,
      ec: ec,
      waterDepth: waterDepth,
      phase: phase,
      deviceId: deviceId,
      timestamp: timestamp,
      serverUreaKgPerAcre: _toDouble(recommended['Urea_kg_per_acre']),
      serverDapKgPerAcre: _toDouble(recommended['DAP_kg_per_acre']),
      serverMopKgPerAcre: _toDouble(recommended['MOP_kg_per_acre']),
      serverLimeKgPerAcre: _toDouble(recommended['Lime_kg_per_acre']),
      serverGypsumKgPerAcre: _toDouble(recommended['Gypsum_kg_per_acre']),
      serverLowEcBoostKg:
          _toDouble(recommended['Low_EC_Fertilizer_Boost_kg']),
      serverWaterRequiredLiters:
          _toDouble(recommended['Phase1_EC_Flush_Water_Liters']),
      serverLlmRecommendation: llmRecommendation,
    );
  }

  /// Attaches server-computed Phase 2 recommendations from /api/phase2/start.
  SoilHealthModel withPhase2Recommendations(
    Map<String, dynamic> recommended, {
    String? llmRecommendation,
  }) {
    return SoilHealthModel(
      nitrogen: nitrogen,
      phosphorus: phosphorus,
      potassium: potassium,
      ph: ph,
      ec: ec,
      waterDepth: waterDepth,
      phase: phase,
      deviceId: deviceId,
      timestamp: timestamp,
      serverOrpFloodWaterLiters:
          _toDouble(recommended['Phase2_ORP_Flood_Water_Liters']),
      serverLlmRecommendation: llmRecommendation,
    );
  }

  /// Returns a copy with selected raw fields overridden.
  SoilHealthModel copyWith({
    double? nitrogen,
    double? phosphorus,
    double? potassium,
    double? ph,
    double? ec,
    double? waterDepth,
    String? phase,
  }) {
    return SoilHealthModel(
      nitrogen: nitrogen ?? this.nitrogen,
      phosphorus: phosphorus ?? this.phosphorus,
      potassium: potassium ?? this.potassium,
      ph: ph ?? this.ph,
      ec: ec ?? this.ec,
      waterDepth: waterDepth ?? this.waterDepth,
      phase: phase ?? this.phase,
      serverUreaKgPerAcre: serverUreaKgPerAcre,
      serverDapKgPerAcre: serverDapKgPerAcre,
      serverMopKgPerAcre: serverMopKgPerAcre,
      serverLimeKgPerAcre: serverLimeKgPerAcre,
      serverGypsumKgPerAcre: serverGypsumKgPerAcre,
      serverLowEcBoostKg: serverLowEcBoostKg,
      serverWaterRequiredLiters: serverWaterRequiredLiters,
      serverOrpFloodWaterLiters: serverOrpFloodWaterLiters,
      serverLlmRecommendation: serverLlmRecommendation,
      deviceId: deviceId,
      timestamp: timestamp,
    );
  }

  bool get isPhase1 => phase == 'phase1';
  bool get isPhase2 => phase == 'phase2';

  static double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0.0;
  }
}
