import 'package:flutter/foundation.dart';
import 'api_service.dart';

class ChatLine {
  final String role;
  final String content;
  ChatLine({required this.role, required this.content});
}

class TestingState extends ChangeNotifier {
  bool phase1On = false;
  bool phase2On = false;

  bool phase1Loading = false;
  bool phase2Loading = false;

  String? phase1SessionId;
  String? phase2SessionId;

  double _lastN = 40;
  double _lastP = 20;
  double _lastK = 15;
  double _lastPh = 6.5;
  double _lastEcUSCm = 800;
  double _lastOrpMv = -100;

  String nitrogenStatus = '';
  String phosphorusStatus = '';
  String potassiumStatus = '';
  String soilAcidityStatus = '';
  String saltLevelStatus = '';

  double nitrogenProgress = 0.0;
  double phosphorusProgress = 0.0;
  double potassiumProgress = 0.0;
  double soilAcidityProgress = 0.0;
  double saltLevelProgress = 0.0;

  // ✅ Units now ppm
  String nitrogenValue = '';
  String phosphorusValue = '';
  String potassiumValue = '';
  String soilAcidityValue = '';
  String saltLevelValue = '';

  String floodedStatusLabel = '';
  String floodedMainMessage = '';
  String floodedRecommendation = '';

  double ureaKgPerAcre = 0.0;
  double dapKgPerAcre = 0.0;
  double mopKgPerAcre = 0.0;
  double limeKgPerAcre = 0.0;
  double gypsumKgPerAcre = 0.0;
  double lowEcFertilizerBoostKg = 0.0;
  double phase1EcFlushWaterLiters = 0.0;
  double phase2OrpFloodWaterLiters = 0.0;

  final List<ChatLine> phase1Chats = [];
  final List<ChatLine> phase2Chats = [];

  Map<String, dynamic>? espLatestData;
  List<dynamic> espHistoryData = [];

  double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0.0;
  }

  List<ChatLine> _parseChats(List<dynamic> raw) {
    return raw.map((e) {
      final m = e as Map<String, dynamic>;
      return ChatLine(
        role: (m['role'] ?? 'assistant').toString(),
        content: (m['content'] ?? '').toString(),
      );
    }).toList();
  }

  String _statusFromValue(String key, double v) {
    final k = key.toLowerCase();
    if (k.contains('water') || k.contains('flush')) {
      if (v == 0) return 'Optimal';
      if (v < 50) return 'Needs Attention';
      return 'High Salinity';
    }
    if (v == 0) return 'Optimal';
    if (v < 1.0) return 'Nutrient Deficient';
    if (v > 80) return 'High Salinity';
    return 'Needs Attention';
  }

  double _progressFromStatus(String status) {
    switch (status) {
      case 'Optimal':
        return 0.8;
      case 'Nutrient Deficient':
        return 0.35;
      case 'High Salinity':
        return 0.9;
      default:
        return 0.55;
    }
  }

  void _applyPhase1(Map<String, dynamic> rec) {
    ureaKgPerAcre = _toDouble(rec['Urea_kg_per_acre']);
    dapKgPerAcre = _toDouble(rec['DAP_kg_per_acre']);
    mopKgPerAcre = _toDouble(rec['MOP_kg_per_acre']);
    limeKgPerAcre = _toDouble(rec['Lime_kg_per_acre']);
    gypsumKgPerAcre = _toDouble(rec['Gypsum_kg_per_acre']);
    lowEcFertilizerBoostKg = _toDouble(rec['Low_EC_Fertilizer_Boost_kg']);
    phase1EcFlushWaterLiters = _toDouble(rec['Phase1_EC_Flush_Water_Liters']);

    // ✅ ppm labels
    nitrogenValue = '${ureaKgPerAcre.toStringAsFixed(2)} ppm';
    phosphorusValue = '${dapKgPerAcre.toStringAsFixed(2)} ppm';
    potassiumValue = '${mopKgPerAcre.toStringAsFixed(2)} ppm';
    soilAcidityValue = '${limeKgPerAcre.toStringAsFixed(2)} ppm';
    saltLevelValue = '${gypsumKgPerAcre.toStringAsFixed(2)} ppm';

    nitrogenStatus = _statusFromValue('Urea_kg_per_acre', ureaKgPerAcre);
    phosphorusStatus = _statusFromValue('DAP_kg_per_acre', dapKgPerAcre);
    potassiumStatus = _statusFromValue('MOP_kg_per_acre', mopKgPerAcre);
    soilAcidityStatus = _statusFromValue('Lime_kg_per_acre', limeKgPerAcre);
    saltLevelStatus = _statusFromValue('Gypsum_kg_per_acre', gypsumKgPerAcre);

    nitrogenProgress = _progressFromStatus(nitrogenStatus);
    phosphorusProgress = _progressFromStatus(phosphorusStatus);
    potassiumProgress = _progressFromStatus(potassiumStatus);
    soilAcidityProgress = _progressFromStatus(soilAcidityStatus);
    saltLevelProgress = _progressFromStatus(saltLevelStatus);
  }

  void _applyPhase2(Map<String, dynamic> rec) {
    phase2OrpFloodWaterLiters = _toDouble(rec['Phase2_ORP_Flood_Water_Liters']);
    if (phase2OrpFloodWaterLiters == 0) {
      floodedStatusLabel = 'Optimal';
      floodedMainMessage = 'No water correction needed right now.';
      floodedRecommendation = 'No action needed.';
    } else if (phase2OrpFloodWaterLiters < 50) {
      floodedStatusLabel = 'Needs Attention';
      floodedMainMessage = 'Mild correction suggested for flooded condition.';
      floodedRecommendation = 'Apply recommended ORP flood water in controlled amount.';
    } else {
      floodedStatusLabel = 'High Salinity';
      floodedMainMessage = 'Strong correction needed in flooded field.';
      floodedRecommendation = 'Apply full recommended flood water and monitor next cycle.';
    }
  }

  Future<void> startPhase1({
    required double n,
    required double p,
    required double k,
    required double ph,
    required double ecUSCm,
  }) async {
    phase1Loading = true;
    notifyListeners();
    try {
      _lastN = n;
      _lastP = p;
      _lastK = k;
      _lastPh = ph;
      _lastEcUSCm = ecUSCm;

      final res = await ApiService.phase1Start(
        n: n,
        p: p,
        k: k,
        ph: ph,
        ecUSCm: ecUSCm,
      );
      final rec = (res['recommended_outputs'] as Map<String, dynamic>? ?? {});
      _applyPhase1(rec);

      phase1On = true;
      phase1SessionId = (res['session_id'] ?? '').toString();
      phase1Chats
        ..clear()
        ..addAll(_parseChats((res['chat_messages'] as List<dynamic>? ?? [])));
    } finally {
      phase1Loading = false;
      notifyListeners();
    }
  }

  Future<void> startPhase2({required double orpMv}) async {
    phase2Loading = true;
    notifyListeners();
    try {
      _lastOrpMv = orpMv;
      final res = await ApiService.phase2Start(orpMv: orpMv);
      final rec = (res['recommended_outputs'] as Map<String, dynamic>? ?? {});
      _applyPhase2(rec);

      phase2On = true;
      phase2SessionId = (res['session_id'] ?? '').toString();
      phase2Chats
        ..clear()
        ..addAll(_parseChats((res['chat_messages'] as List<dynamic>? ?? [])));
    } finally {
      phase2Loading = false;
      notifyListeners();
    }
  }

  Future<void> _ensurePhase1Session() async {
    if (phase1SessionId != null && phase1SessionId!.isNotEmpty) return;
    final res = await ApiService.phase1Start(
      n: _lastN,
      p: _lastP,
      k: _lastK,
      ph: _lastPh,
      ecUSCm: _lastEcUSCm,
    );
    phase1SessionId = (res['session_id'] ?? '').toString();
    phase1Chats
      ..clear()
      ..addAll(_parseChats((res['chat_messages'] as List<dynamic>? ?? [])));
    notifyListeners();
  }

  Future<void> _ensurePhase2Session() async {
    if (phase2SessionId != null && phase2SessionId!.isNotEmpty) return;
    final res = await ApiService.phase2Start(orpMv: _lastOrpMv);
    phase2SessionId = (res['session_id'] ?? '').toString();
    phase2Chats
      ..clear()
      ..addAll(_parseChats((res['chat_messages'] as List<dynamic>? ?? [])));
    notifyListeners();
  }

  Future<void> sendPhase1Message(String text) async {
    if (!phase1On) return;
    final msg = text.trim();
    if (msg.isEmpty) return;

    await _ensurePhase1Session();
    phase1Chats.add(ChatLine(role: 'user', content: msg));
    notifyListeners();

    final res = await ApiService.chatFollowup(sessionId: phase1SessionId!, message: msg);
    phase1Chats
      ..clear()
      ..addAll(_parseChats((res['chat_messages'] as List<dynamic>? ?? [])));
    notifyListeners();
  }

  Future<void> sendPhase2Message(String text) async {
    if (!phase2On) return;
    final msg = text.trim();
    if (msg.isEmpty) return;

    await _ensurePhase2Session();
    phase2Chats.add(ChatLine(role: 'user', content: msg));
    notifyListeners();

    final res = await ApiService.chatFollowup(sessionId: phase2SessionId!, message: msg);
    phase2Chats
      ..clear()
      ..addAll(_parseChats((res['chat_messages'] as List<dynamic>? ?? [])));
    notifyListeners();
  }

  Future<void> loadPhase1ChatHistory() async {
    if (phase1SessionId == null || phase1SessionId!.isEmpty) return;
    final res = await ApiService.chatHistory(phase1SessionId!);
    phase1Chats
      ..clear()
      ..addAll(_parseChats((res['chat_messages'] as List<dynamic>? ?? [])));
    notifyListeners();
  }

  Future<void> loadPhase2ChatHistory() async {
    if (phase2SessionId == null || phase2SessionId!.isEmpty) return;
    final res = await ApiService.chatHistory(phase2SessionId!);
    phase2Chats
      ..clear()
      ..addAll(_parseChats((res['chat_messages'] as List<dynamic>? ?? [])));
    notifyListeners();
  }

  Future<void> refreshEspLatest() async {
    espLatestData = await ApiService.espLatest();
    notifyListeners();
  }

  Future<void> refreshEspHistory({int limit = 20}) async {
    final res = await ApiService.espHistory(limit: limit);
    if (res['items'] is List) {
      espHistoryData = res['items'] as List<dynamic>;
    } else if (res['data'] is List) {
      espHistoryData = res['data'] as List<dynamic>;
    } else {
      espHistoryData = [res];
    }
    notifyListeners();
  }

  Future<void> sendEspIngest(Map<String, dynamic> payload) async {
    await ApiService.espIngest(payload);
    await refreshEspLatest();
  }

  void stopPhase1() {
    phase1On = false;
    phase1Loading = false;
    phase1SessionId = null;
    phase1Chats.clear();
    notifyListeners();
  }

  void stopPhase2() {
    phase2On = false;
    phase2Loading = false;
    phase2SessionId = null;
    phase2Chats.clear();
    notifyListeners();
  }
}