import 'package:flutter/foundation.dart';
import 'soil_health_model.dart';
import 'api_service.dart';
import 'sensor_reading.dart';
import 'sensor_repository.dart';

// ─── Chat model ───────────────────────────────────────────────────────────────

class ChatLine {
  final String role; // 'user' or 'assistant'
  final String content;
  ChatLine({required this.role, required this.content});
}

// ─── Status helpers (raw sensor → label) ──────────────────────────────────────

String _nitrogenStatus(double v) {
  if (v < 40) return 'Low';
  if (v <= 80) return 'Optimal';
  return 'High';
}

String _phosphorusStatus(double v) {
  if (v < 30) return 'Low';
  if (v <= 70) return 'Optimal';
  return 'High';
}

String _potassiumStatus(double v) {
  if (v < 30) return 'Low';
  if (v <= 100) return 'Optimal';
  return 'High';
}

String _phStatus(double v) {
  if (v < 5.5) return 'Too Acidic';
  if (v < 6.0) return 'Slightly Acidic';
  if (v <= 7.5) return 'Optimal';
  return 'Alkaline';
}

String _ecStatus(double v) {
  if (v < 0.8) return 'Low';
  if (v <= 1.5) return 'Optimal';
  return 'High';
}

String _waterDepthStatus(double v) {
  if (v < 5) return 'Low';
  if (v <= 15) return 'Optimal';
  return 'High';
}

double _progressForStatus(String s) {
  switch (s) {
    case 'Optimal':
      return 0.75;
    case 'Low':
      return 0.20;
    case 'High':
      return 0.90;
    case 'Slightly Acidic':
      return 0.55;
    case 'Too Acidic':
      return 0.15;
    case 'Alkaline':
      return 0.88;
    default:
      return 0.50;
  }
}

// ─── Phase status enum (idle → loading → success | error) ────────────────────

enum PhaseStatus { idle, loading, success, error }

// ─── Provider ─────────────────────────────────────────────────────────────────

class SoilHealthState extends ChangeNotifier {
  // Temporary guard: disable chatbot backend until server chat is stable.
  static const bool _chatBackendEnabled = true;
  static const bool _useDummyReadingsForTesting = false;
  static const bool _useFirebaseReadings = true;

  // ── Per-phase isolated state ──────────────────────────────────────────────
  SoilHealthModel? _phase1Model;
  SoilHealthModel? _phase2Model;

  // Explicit 4-state enum per phase: idle | loading | success | error
  final Map<String, PhaseStatus> _phaseStatus = {
    'phase1': PhaseStatus.idle,
    'phase2': PhaseStatus.idle,
  };

  // Derived booleans (kept for backward compat with existing screens)
  bool get _isPhase1Active => _phaseStatus['phase1'] == PhaseStatus.success;
  bool get _isPhase2Active => _phaseStatus['phase2'] == PhaseStatus.success;
  bool get _isPhase1Loading => _phaseStatus['phase1'] == PhaseStatus.loading;
  bool get _isPhase2Loading => _phaseStatus['phase2'] == PhaseStatus.loading;

  final Map<String, String?> _phaseErrors = {
    'phase1': null,
    'phase2': null,
  };

  final Map<String, bool> _hasAdvice = {
    'phase1': false,
    'phase2': false,
  };
  final Map<String, bool> _adviceLoading = {
    'phase1': false,
    'phase2': false,
  };
  final Map<String, String?> _adviceErrors = {
    'phase1': null,
    'phase2': null,
  };

  // ── Per-phase chat state ──────────────────────────────────────────────────
  final Map<String, String?> _chatSessionIds = {
    'phase1': null,
    'phase2': null,
  };
  final Map<String, List<ChatLine>> _chatHistories = {
    'phase1': [],
    'phase2': [],
  };
  final Map<String, bool> _chatLoadings = {
    'phase1': false,
    'phase2': false,
  };
  final Map<String, String?> _chatErrors = {
    'phase1': null,
    'phase2': null,
  };

  // ── Global getters (backward-compat + cross-screen) ───────────────────────

  /// True if at least one phase is active.
  bool get isActive => _isPhase1Active || _isPhase2Active;

  /// True if at least one phase is loading.
  bool get isLoading => _isPhase1Loading || _isPhase2Loading;

  String? get errorMessage => _phaseErrors['phase1'] ?? _phaseErrors['phase2'];
  String? errorMessageForPhase(String phase) => _phaseErrors[phase];
  bool hasAdviceForPhase(String phase) => _hasAdvice[phase] ?? false;
  bool isAdviceLoading(String phase) => _adviceLoading[phase] ?? false;
  String? adviceErrorForPhase(String phase) => _adviceErrors[phase];

  // ── Phase-specific getters ────────────────────────────────────────────────

  SoilHealthModel? getModel(String phase) =>
      phase == 'phase1' ? _phase1Model : _phase2Model;

  bool isActivePhase(String phase) =>
      phase == 'phase1' ? _isPhase1Active : _isPhase2Active;

  bool isLoadingPhase(String phase) =>
      phase == 'phase1' ? _isPhase1Loading : _isPhase2Loading;

  /// Explicit 4-state enum for the given phase: idle | loading | success | error
  PhaseStatus phaseStatus(String phase) =>
      _phaseStatus[phase] ?? PhaseStatus.idle;

  // ── Computed display values (raw sensor readings, phase-parameterised) ────

  String nitrogenValue(String phase) {
    final m = getModel(phase);
    return m != null ? '${m.nitrogen.toStringAsFixed(1)} ppm' : '';
  }

  String nitrogenStatus(String phase) {
    final m = getModel(phase);
    return m != null ? _nitrogenStatus(m.nitrogen) : '';
  }

  double nitrogenProgress(String phase) =>
      _progressForStatus(nitrogenStatus(phase));

  String phosphorusValue(String phase) {
    final m = getModel(phase);
    return m != null ? '${m.phosphorus.toStringAsFixed(1)} ppm' : '';
  }

  String phosphorusStatus(String phase) {
    final m = getModel(phase);
    return m != null ? _phosphorusStatus(m.phosphorus) : '';
  }

  double phosphorusProgress(String phase) =>
      _progressForStatus(phosphorusStatus(phase));

  String potassiumValue(String phase) {
    final m = getModel(phase);
    return m != null ? '${m.potassium.toStringAsFixed(1)} ppm' : '';
  }

  String potassiumStatus(String phase) {
    final m = getModel(phase);
    return m != null ? _potassiumStatus(m.potassium) : '';
  }

  double potassiumProgress(String phase) =>
      _progressForStatus(potassiumStatus(phase));

  String soilAcidityValue(String phase) {
    final m = getModel(phase);
    return m != null ? 'pH ${m.ph.toStringAsFixed(1)}' : '';
  }

  String soilAcidityStatus(String phase) {
    final m = getModel(phase);
    return m != null ? _phStatus(m.ph) : '';
  }

  double soilAcidityProgress(String phase) =>
      _progressForStatus(soilAcidityStatus(phase));

  String saltLevelValue(String phase) {
    final m = getModel(phase);
    return m != null ? '${(m.ec * 1000).toStringAsFixed(0)} µS/cm' : '';
  }

  String saltLevelStatus(String phase) {
    final m = getModel(phase);
    return m != null ? _ecStatus(m.ec) : '';
  }

  double saltLevelProgress(String phase) =>
      _progressForStatus(saltLevelStatus(phase));

  String waterDepthValue(String phase) {
    final m = getModel(phase);
    return m != null ? '${m.waterDepth.toStringAsFixed(1)} cm' : '';
  }

  String waterDepthStatus(String phase) {
    final m = getModel(phase);
    return m != null ? _waterDepthStatus(m.waterDepth) : '';
  }

  double waterDepthProgress(String phase) =>
      _progressForStatus(waterDepthStatus(phase));

  // ── Server-computed fertiliser recommendations (Phase 1) ─────────────────
  // These come directly from /api/esp/phase1 → recommended_outputs.
  // Returns 0.0 when not yet fetched (phase not active).

  double ureaKgPerAcre(String phase) =>
      getModel(phase)?.serverUreaKgPerAcre ?? 0.0;

  double dapKgPerAcre(String phase) =>
      getModel(phase)?.serverDapKgPerAcre ?? 0.0;

  double mopKgPerAcre(String phase) =>
      getModel(phase)?.serverMopKgPerAcre ?? 0.0;

  double limeKgPerAcre(String phase) =>
      getModel(phase)?.serverLimeKgPerAcre ?? 0.0;

  double gypsumKgPerAcre(String phase) =>
      getModel(phase)?.serverGypsumKgPerAcre ?? 0.0;

  double lowEcFertilizerBoostKg(String phase) =>
      getModel(phase)?.serverLowEcBoostKg ?? 0.0;

  double waterRequiredLiters(String phase) =>
      getModel(phase)?.serverWaterRequiredLiters ?? 0.0;

  // ── Phase 2 recommendation ───────────────────────────────────────────────

  double orpFloodWaterLiters(String phase) =>
      getModel(phase)?.serverOrpFloodWaterLiters ?? 0.0;

  String llmRecommendation(String phase) =>
      getModel(phase)?.serverLlmRecommendation?.trim() ?? '';

  // ── Chat getters (phase-scoped) ───────────────────────────────────────────

  List<ChatLine> chatHistory(String phase) =>
      List.unmodifiable(_chatHistories[phase] ?? []);

  bool hasChatSession(String phase) => _chatSessionIds[phase] != null;

  bool isChatLoading(String phase) => _chatLoadings[phase] ?? false;

  String? chatErrorForPhase(String phase) => _chatErrors[phase];

  // ── Actions ───────────────────────────────────────────────────────────────

  /// Start a specific phase.
  ///
  /// Step 1 – GET /api/test/demo  → raw sensor readings (N, P, K, pH, EC)
  /// Step 2 – POST /api/phase1/start or /api/phase2/start → recommendations + chat
  ///
  /// Returns [ApiResult<SoilHealthModel>] so the caller handles errors without
  /// catching raw exceptions.
  Future<ApiResult<SoilHealthModel>> startPhase(String phase) async {
    _phaseErrors[phase] = null;
    _hasAdvice[phase] = false;
    _adviceLoading[phase] = true;
    _adviceErrors[phase] = null;
    _chatSessionIds[phase] = null;
    _chatHistories[phase] = [];
    _chatLoadings[phase] = false;
    _chatErrors[phase] = null;
    _phaseStatus[phase] = PhaseStatus.loading; // ── state: loading
    notifyListeners();

    // ── Step 1: Fetch raw readings ─────────────────────────────────────────
    final sensorResult = _useFirebaseReadings
        ? await SensorRepository.fetchFromFirebase(phase: phase)
        : await SensorRepository.fetchDemo(phase: phase);
    if (sensorResult is ApiError<SensorReading>) {
      _phaseErrors[phase] = _useFirebaseReadings
          ? 'Waiting for Firebase / No data available'
          : 'Waiting for server / No data available';
      _phaseStatus[phase] = PhaseStatus.error; // ── state: error
      notifyListeners();
      return ApiError(_phaseErrors[phase]!);
    }
    final reading = (sensorResult as ApiSuccess<SensorReading>).data;
    final SoilHealthModel baseModel = SoilHealthModel(
      nitrogen: reading.safeNitrogen,
      phosphorus: reading.safePhosphorus,
      potassium: reading.safePotassium,
      ph: reading.safePh,
      ec: reading.safeEc,
      waterDepth: reading.safeWaterDepth,
      phase: phase,
      deviceId: reading.deviceId,
      timestamp: reading.timestamp,
    );

    SoilHealthModel model = baseModel;

    // ── Step 2: Fetch server-computed recommendations + chat session ──────
    try {
      if (phase == 'phase1') {
        final apiPh = model.ph.clamp(3.5, 9.0);
        final res = await ApiService.phase1Start(
          n: model.nitrogen,
          p: model.phosphorus,
          k: model.potassium,
          ph: apiPh,
          ecUSCm: model.ec * 1000, // dS/m → µS/cm
          deviceId: model.deviceId,
          timestamp: model.timestamp,
        );
        final rec = _validatedPhase1Recommendations(res);
        final llmText = _parseLlmRecommendation(res);
        model = model.withPhase1Recommendations(
          rec,
          llmRecommendation: llmText,
        );
        _hasAdvice[phase] = true;
        _applyChatBootstrap(phase, res, llmText);
      } else {
        final phase2OrpMv = model.waterDepth;
        final res = await ApiService.phase2Start(
          orpMv: phase2OrpMv,
          deviceId: model.deviceId,
          timestamp: model.timestamp,
        );
        final rec = _validatedPhase2Recommendations(res);
        final llmText = _parseLlmRecommendation(res);
        model = model.withPhase2Recommendations(
          rec,
          llmRecommendation: llmText,
        );
        _hasAdvice[phase] = true;
        _applyChatBootstrap(phase, res, llmText);
      }
    } catch (e) {
      _adviceErrors[phase] =
          e.toString().replaceFirst('Exception: ', 'Unable to load advice: ');
    } finally {
      _adviceLoading[phase] = false;
    }

    if (phase == 'phase1') {
      _phase1Model = model;
    } else {
      _phase2Model = model;
    }
    _phaseStatus[phase] = PhaseStatus.success; // ── state: success
    notifyListeners();
    return ApiSuccess(model);
  }

  void _applyChatBootstrap(
    String phase,
    Map<String, dynamic> response,
    String? llmText,
  ) {
    final sessionId = (response['session_id'] ?? '').toString().trim();
    if (sessionId.isNotEmpty) {
      _chatSessionIds[phase] = sessionId;
    }

    final msgs = response['chat_messages'];
    if (msgs is List && msgs.isNotEmpty) {
      _chatHistories[phase] = _parseChat(msgs);
      return;
    }

    if (llmText != null && llmText.isNotEmpty) {
      _chatHistories[phase] = [
        ChatLine(role: 'assistant', content: llmText),
      ];
    }
  }

  Map<String, dynamic> _validatedPhase1Recommendations(
      Map<String, dynamic> response) {
    final rawPhase = (response['phase'] ?? '').toString().trim();
    if (rawPhase.isNotEmpty && rawPhase != 'phase1') {
      throw Exception('Invalid advice response phase: $rawPhase');
    }

    final rec = response['recommended_outputs'];
    if (rec is! Map<String, dynamic>) {
      throw Exception('Advice response missing recommended_outputs');
    }

    const required = <String>{
      'Urea_kg_per_acre',
      'DAP_kg_per_acre',
      'MOP_kg_per_acre',
      'Lime_kg_per_acre',
      'Gypsum_kg_per_acre',
      'Low_EC_Fertilizer_Boost_kg',
      'Phase1_EC_Flush_Water_Liters',
    };
    final missing = required.where((k) => !rec.containsKey(k)).toList();
    if (missing.isNotEmpty) {
      throw Exception('Advice response missing keys: ${missing.join(', ')}');
    }

    return rec;
  }

  Map<String, dynamic> _validatedPhase2Recommendations(
      Map<String, dynamic> response) {
    final rawPhase = (response['phase'] ?? '').toString().trim();
    if (rawPhase.isNotEmpty && rawPhase != 'phase2') {
      throw Exception('Invalid advice response phase: $rawPhase');
    }

    final rec = response['recommended_outputs'];
    if (rec is! Map<String, dynamic>) {
      throw Exception('Advice response missing recommended_outputs');
    }

    if (!rec.containsKey('Phase2_ORP_Flood_Water_Liters')) {
      throw Exception(
          'Advice response missing key: Phase2_ORP_Flood_Water_Liters');
    }
    return rec;
  }

  String? _parseLlmRecommendation(Map<String, dynamic> response) {
    final raw = response['llm_recommendation'];
    if (raw is String && raw.trim().isNotEmpty) {
      return raw.trim();
    }
    return null;
  }

  /// Stop a specific phase and reset its chat session.
  void stopPhase(String phase) {
    if (phase == 'phase1') {
      _phase1Model = null;
    } else {
      _phase2Model = null;
    }
    _phaseStatus[phase] = PhaseStatus.idle; // ── state: idle
    _phaseErrors[phase] = null;
    _hasAdvice[phase] = false;
    _adviceLoading[phase] = false;
    _adviceErrors[phase] = null;
    _chatSessionIds[phase] = null;
    _chatHistories[phase] = [];
    _chatLoadings[phase] = false;
    _chatErrors[phase] = null;
    notifyListeners();
  }

  /// Stop ALL phases at once (e.g. logout).
  void stopAll() {
    _phase1Model = null;
    _phase2Model = null;
    _phaseStatus['phase1'] = PhaseStatus.idle;
    _phaseStatus['phase2'] = PhaseStatus.idle;
    _chatSessionIds['phase1'] = null;
    _chatSessionIds['phase2'] = null;
    _chatHistories['phase1'] = [];
    _chatHistories['phase2'] = [];
    _chatLoadings['phase1'] = false;
    _chatLoadings['phase2'] = false;
    _chatErrors['phase1'] = null;
    _chatErrors['phase2'] = null;
    _phaseErrors['phase1'] = null;
    _phaseErrors['phase2'] = null;
    _hasAdvice['phase1'] = false;
    _hasAdvice['phase2'] = false;
    _adviceLoading['phase1'] = false;
    _adviceLoading['phase2'] = false;
    _adviceErrors['phase1'] = null;
    _adviceErrors['phase2'] = null;
    notifyListeners();
  }

  // ── Chat ──────────────────────────────────────────────────────────────────

  List<ChatLine> _parseChat(List<dynamic> raw) {
    return raw.map((e) {
      final m = e as Map<String, dynamic>;
      return ChatLine(
        role: (m['role'] ?? 'assistant').toString(),
        content: (m['content'] ?? '').toString(),
      );
    }).toList();
  }

  Future<void> _ensureChatSession(String phase) async {
    if (_chatSessionIds[phase] != null) return;
    final model = getModel(phase);
    if (model == null) return;

    final Map<String, dynamic> res;
    if (phase == 'phase1') {
      final apiPh = model.ph.clamp(3.5, 9.0);
      res = await ApiService.phase1Start(
        n: model.nitrogen,
        p: model.phosphorus,
        k: model.potassium,
        ph: apiPh,
        ecUSCm: model.ec * 1000, // dS/m → µS/cm
        deviceId: model.deviceId,
        timestamp: model.timestamp,
      );
    } else {
      res = await ApiService.phase2Start(
        orpMv: model.waterDepth, // ORP proxy until real sensor available
        deviceId: model.deviceId,
        timestamp: model.timestamp,
      );
    }

    final sessionId = (res['session_id'] ?? '').toString().trim();
    if (sessionId.isEmpty) {
      throw Exception('Chat service unavailable');
    }
    _chatSessionIds[phase] = sessionId;
    final msgs = res['chat_messages'];
    if (msgs is List && (_chatHistories[phase]?.isEmpty ?? true)) {
      _chatHistories[phase] = _parseChat(msgs);
    }
  }

  Future<void> sendChatMessage(String phase, String message) async {
    if (!isActivePhase(phase)) return;
    final trimmed = message.trim();
    if (trimmed.isEmpty) return;

    _chatErrors[phase] = null;

    // Optimistically add user bubble
    _chatHistories[phase] = [
      ...(_chatHistories[phase] ?? []),
      ChatLine(role: 'user', content: trimmed),
    ];
    _chatLoadings[phase] = true;
    notifyListeners();

    if (!_chatBackendEnabled) {
      _chatLoadings[phase] = false;
      _chatErrors[phase] = 'Server is unavailable.';
      notifyListeners();
      return;
    }

    try {
      await _ensureChatSession(phase);

      final sessionId = _chatSessionIds[phase];
      if (sessionId == null || sessionId.isEmpty) {
        throw Exception('Chat service unavailable');
      }

      final res = await ApiService.chatFollowup(
        sessionId: sessionId,
        message: trimmed,
      );

      final msgs = res['chat_messages'];
      if (msgs is List) {
        _chatHistories[phase] = _parseChat(msgs);
      }
    } catch (_) {
      _chatErrors[phase] = 'Server is unavailable.';
    } finally {
      _chatLoadings[phase] = false;
      notifyListeners();
    }
  }

}
