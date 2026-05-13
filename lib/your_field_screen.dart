import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'translated_text.dart';
import 'alert_state.dart';
import 'history_state.dart';
import 'soil_health_state.dart';
import 'soil_health_model.dart';
import 'language_provider.dart';
import 'sensor_repository.dart';

/// Strips markdown bold/heading markers from LLM responses.
String _stripMd(String t) => t
    .replaceAll('**', '')
    .replaceAll('\n## ', '\n')
    .replaceAll('\n# ', '\n')
    .replaceAll('\n* ', '\n\u2022 ')
    .trim();

/// Phase analysis state — drives countdown UI.
enum AppState { idle, phase1Running, phase2Running, complete }

class YourFieldScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateTo;

  const YourFieldScreen({Key? key, this.onNavigateTo}) : super(key: key);

  @override
  State<YourFieldScreen> createState() => _YourFieldScreenState();
}

class _YourFieldScreenState extends State<YourFieldScreen> {
  int selectedTab = 0; // 0 = Phase 1, 1 = Phase 2
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();

  // ── Countdown / buffering state ──────────────────────────────────────────
  AppState _appState = AppState.idle;
  String _countdownPhase = ''; // 'phase1' | 'phase2'
  int _secondsLeft = 0;
  int _totalSeconds = 90;
  Timer? _countdownTimer;
  Timer? _bgFetchTimer;

  // ── ON / OFF toggle ────────────────────────────────────────────────────────

  void _togglePhase() {
    HapticFeedback.mediumImpact();
    final soil = context.read<SoilHealthState>();
    final phaseKey = selectedTab == 0 ? 'phase1' : 'phase2';
    final isRunning = _appState == AppState.phase1Running ||
        _appState == AppState.phase2Running;

    // Same phase while counting → cancel and return to idle
    if (isRunning && _countdownPhase == phaseKey) {
      _cancelCountdown();
      _showSnack(phaseKey == 'phase1' ? 'Phase 1 stopped' : 'Phase 2 stopped');
      return;
    }
    // Phase complete → turn OFF
    if (soil.isActivePhase(phaseKey) && !isRunning) {
      _cancelCountdown();
      soil.stopPhase(phaseKey);
      _showSnack(phaseKey == 'phase1'
          ? 'Phase 1 machine turned OFF'
          : 'Phase 2 machine turned OFF');
      return;
    }
    // Start fresh: cancel existing, stop other, begin countdown
    _cancelCountdown();
    final other = phaseKey == 'phase1' ? 'phase2' : 'phase1';
    if (soil.isActivePhase(other)) soil.stopPhase(other);
    _startCountdown(phaseKey);
  }

  // ── Countdown lifecycle ──────────────────────────────────────────────────────────

  void _startCountdown(String phaseKey) {
    final total = phaseKey == 'phase1' ? 90 : 60;
    setState(() {
      _appState = phaseKey == 'phase1'
          ? AppState.phase1Running : AppState.phase2Running;
      _countdownPhase = phaseKey;
      _secondsLeft = total;
      _totalSeconds = total;
    });
    _bgFetchTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      SensorRepository.fetchFromFirebase(phase: phaseKey);
    });
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_secondsLeft > 1) {
        setState(() => _secondsLeft--);
      } else {
        setState(() => _secondsLeft = 0);
        _onCountdownComplete();
      }
    });
  }

  Future<void> _onCountdownComplete() async {
    _bgFetchTimer?.cancel(); _bgFetchTimer = null;
    _countdownTimer?.cancel(); _countdownTimer = null;
    final phaseKey = _countdownPhase;
    setState(() => _appState = AppState.complete);

    final soil = context.read<SoilHealthState>();
    final historyState = context.read<HistoryState>();
    final alertState = context.read<AlertState>();
    final result = await soil.startPhase(phaseKey);

    if (result is ApiError) {
      if (mounted) setState(() => _appState = AppState.idle);
      _showErrorSnack((result as ApiError).message);
      return;
    }
    final model = (result as ApiSuccess<SoilHealthModel>).data;
    final bool isPhase1 = phaseKey == 'phase1';
    final readings = <String, String>{
      'N': '${model.nitrogen.toStringAsFixed(1)} ppm',
      'P': '${model.phosphorus.toStringAsFixed(1)} ppm',
      'K': '${model.potassium.toStringAsFixed(1)} ppm',
      'pH': model.ph.toStringAsFixed(1),
      'EC': '${(model.ec * 1000).toStringAsFixed(0)} µS/cm',
      if (!isPhase1) 'ORP': '${model.waterDepth.toStringAsFixed(0)} mV',
    };
    final recommendations = <String, String>{
      if (isPhase1) ...{
        'Urea': '${(model.serverUreaKgPerAcre ?? 0).toStringAsFixed(2)} kg/acre',
        'DAP': '${(model.serverDapKgPerAcre ?? 0).toStringAsFixed(2)} kg/acre',
        'MOP': '${(model.serverMopKgPerAcre ?? 0).toStringAsFixed(2)} kg/acre',
        'Lime': '${(model.serverLimeKgPerAcre ?? 0).toStringAsFixed(2)} kg/acre',
        'Gypsum': '${(model.serverGypsumKgPerAcre ?? 0).toStringAsFixed(2)} kg/acre',
        'Low EC Boost': '${(model.serverLowEcBoostKg ?? 0).toStringAsFixed(2)} kg',
        'Water Required': '${(model.serverWaterRequiredLiters ?? 0).toStringAsFixed(2)} L',
      } else ...{
        'ORP Water Adjustment':
            '${(model.serverOrpFloodWaterLiters ?? 0).toStringAsFixed(2)} L',
      }
    };
    final statusLabel = isPhase1
        ? (soil.nitrogenStatus(phaseKey) == 'Optimal' &&
                soil.phosphorusStatus(phaseKey) == 'Optimal' &&
                soil.potassiumStatus(phaseKey) == 'Optimal' &&
                soil.saltLevelStatus(phaseKey) == 'Optimal'
            ? 'Healthy' : 'Needs Attention')
        : (soil.waterDepthStatus(phaseKey) == 'Optimal' ? 'Healthy' : 'Needs Attention');
    historyState.addEntry(
      title: 'Soil Check',
      phase: isPhase1 ? 'Phase 1 - Soil Preparation' : 'Phase 2 - Flooded Field',
      statusLabel: statusLabel,
      isProblem: statusLabel != 'Healthy',
      readings: readings,
      recommendations: recommendations,
    );
    // Sync alerts so the Alerts screen reflects the new readings automatically
    alertState.syncAlertsFromSoilState(soil);
    _showSnack(isPhase1 ? 'Phase 1 analysis complete!' : 'Phase 2 analysis complete!');
  }

  void _cancelCountdown() {
    _countdownTimer?.cancel(); _bgFetchTimer?.cancel();
    _countdownTimer = null; _bgFetchTimer = null;
    if (mounted) setState(() { _appState = AppState.idle; _secondsLeft = 0; _countdownPhase = ''; });
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        duration: const Duration(milliseconds: 1500),
      ),
    );
  }

  void _showErrorSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded,
                color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFD64545),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _scrollChatToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }


  @override
  void dispose() {
    _chatController.dispose();
    _chatScrollController.dispose();
    _countdownTimer?.cancel();
    _bgFetchTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = context.watch<AlertState>().unreadCount;
    final lang = context.watch<LanguageProvider>();
    final soil = context.watch<SoilHealthState>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F1EB),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ───────────────────────────────────────────────
                const TranslatedText(
                  'Your Field',
                  style: TextStyle(
                      fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Monitor and control your field sensors',
                  style: TextStyle(fontSize: 14, color: Colors.black45),
                ),
                const SizedBox(height: 20),

                // ── Phase Tab Buttons ─────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: _buildTabButton(
                        label: lang.t('soil_prep'),
                        icon: Icons.layers_rounded,
                        isSelected: selectedTab == 0,
                        // Tab switch — each phase keeps its own independent state
                        onTap: () => setState(() => selectedTab = 0),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildTabButton(
                        label: lang.t('flooded_field'),
                        icon: Icons.water_drop_rounded,
                        isSelected: selectedTab == 1,
                        onTap: () => setState(() => selectedTab = 1),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // ── Testing Box ───────────────────────────────────────────
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.05),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey(selectedTab),
                    child: _buildTestingBox(lang),
                  ),
                ),

                const SizedBox(height: 14),

                // ── Chat Bar (visible only when sensor is ON) ─────────────
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.06),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child:
                      soil.isActivePhase(selectedTab == 0 ? 'phase1' : 'phase2')
                          ? KeyedSubtree(
                              key: const ValueKey('chatbar'),
                              child: _buildChatBar(soil, lang),
                            )
                          : const SizedBox.shrink(
                              key: ValueKey('chatbar_hidden'),
                            ),
                ),

                const SizedBox(height: 20),

                // ── Quick Actions ─────────────────────────────────────────
                TranslatedText(
                  'Quick Actions',
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),

                Row(
                  children: [
                    Expanded(
                      child: _buildQuickActionCard(
                        icon: Icons.eco_rounded,
                        label: lang.t('field_health'),
                        backgroundColor: const Color(0xFFE8F0ED),
                        iconColor: const Color(0xFF2D5F4C),
                        onTap: () => widget.onNavigateTo?.call(1),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildQuickActionCard(
                        icon: Icons.lightbulb_rounded,
                        label: lang.t('advice'),
                        backgroundColor: const Color(0xFFFAF0E8),
                        iconColor: const Color(0xFFB8956A),
                        onTap: () => widget.onNavigateTo?.call(2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: _buildQuickActionCard(
                        icon: Icons.notifications_rounded,
                        label: lang.t('alerts'),
                        backgroundColor: const Color(0xFFFCEBEB),
                        iconColor: const Color(0xFFD64545),
                        badgeCount: unreadCount,
                        onTap: () => widget.onNavigateTo?.call(3),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildQuickActionCard(
                        icon: Icons.history_rounded,
                        label: lang.t('history'),
                        backgroundColor: const Color(0xFFEBECF5),
                        iconColor: const Color(0xFF5B64B8),
                        onTap: () => widget.onNavigateTo?.call(4),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Testing Box ─────────────────────────────────────────────────────────────

  Widget _buildTestingBox(LanguageProvider lang) {
    final soil = context.watch<SoilHealthState>();
    final phase = selectedTab == 0 ? 'phase1' : 'phase2';
    final machineOn = soil.isActivePhase(phase);
    final loading = soil.isLoadingPhase(phase);
    final phaseError = soil.errorMessageForPhase(phase);
    final isCounting = (_appState == AppState.phase1Running ||
            _appState == AppState.phase2Running) &&
        _countdownPhase == phase;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        isCounting
                            ? (phase == 'phase1'
                                ? 'Analyzing Soil Data...'
                                : 'Deep Analysis in Progress...')
                            : machineOn ? 'Analysis Complete' : 'Machine Standby',
                        key: ValueKey('$isCounting-$machineOn'),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isCounting
                              ? const Color(0xFFD4A249)
                              : machineOn
                                  ? const Color(0xFF2D5F4C)
                                  : Colors.black54,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        isCounting
                            ? 'Tap button to stop'
                            : machineOn
                                ? 'Tap OFF to stop reading'
                                : 'Press ON to start testing',
                        key: ValueKey('sub-$isCounting-$machineOn'),
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black38),
                      ),
                    ),
                  ],
                ),
              ),

              // ── ON / OFF Button ──────────────────────────────────────
              GestureDetector(
                onTap: loading ? null : _togglePhase,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: loading
                        ? Colors.grey.shade400
                        : isCounting
                            ? const Color(0xFFD4A249)
                            : machineOn
                                ? const Color(0xFFD64545)
                                : const Color(0xFF2D5F4C),
                    boxShadow: [
                      BoxShadow(
                        color: (isCounting
                                ? const Color(0xFFD4A249)
                                : machineOn
                                    ? const Color(0xFFD64545)
                                    : const Color(0xFF2D5F4C))
                            .withValues(alpha: 0.4),
                        blurRadius: 14,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: isCounting
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$_secondsLeft',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                                height: 1.0,
                              ),
                            ),
                            const Text('sec',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 9)),
                          ],
                        )
                      : loading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.5, color: Colors.white),
                            )
                          : AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: Text(
                                machineOn ? 'OFF' : 'ON',
                                key: ValueKey(machineOn),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                ),
              ),
            ],
          ),

          // Countdown panel
          if (isCounting) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8EC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color:
                        const Color(0xFFD4A249).withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFFD4A249)),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        phase == 'phase1'
                            ? 'Analyzing Soil Data...'
                            : 'Deep Analysis in Progress...',
                        style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF8A6D3B),
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _totalSeconds > 0
                          ? 1.0 - (_secondsLeft / _totalSeconds)
                          : 1.0,
                      backgroundColor: const Color(0xFFD4A249)
                          .withValues(alpha: 0.15),
                      color: const Color(0xFFD4A249),
                      minHeight: 5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Buffering sensor data... ($_secondsLeft s remaining)',
                    style: const TextStyle(
                        fontSize: 11, color: Colors.black38),
                  ),
                ],
              ),
            ),
          ],

          // Loading indicator (API call after countdown)
          if (loading && !isCounting) ...[
            const SizedBox(height: 14),
            const Row(
              children: [
                SizedBox(
                  width: 18, height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Color(0xFF2D5F4C)),
                ),
                SizedBox(width: 10),
                Text('Processing results...',
                    style:
                        TextStyle(fontSize: 13, color: Colors.black54)),
              ],
            ),
          ],

          // Inline error banner — shown when fetch failed (phase off, not loading)
          if (!machineOn && !loading && phaseError != null) ...[
            const SizedBox(height: 12),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFCEBEB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFD64545).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error_outline_rounded,
                      color: Color(0xFFD64545), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      phaseError,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFD64545),
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Status summary when active
          if (machineOn && !loading) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F7F4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded,
                      color: Color(0xFF2D5F4C), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      selectedTab == 0
                          ? 'Phase 1 data loaded — check Health & Advice tabs'
                          : 'Phase 2 data loaded — check Health & Advice tabs',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF2D5F4C),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.center,
              child: selectedTab == 0
                  ? Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _buildReadingTile('N', soil.nitrogenValue(phase),
                            icon: Icons.eco_rounded),
                        _buildReadingTile('P', soil.phosphorusValue(phase),
                            icon: Icons.bolt_rounded),
                        _buildReadingTile('K', soil.potassiumValue(phase),
                            icon: Icons.grain_rounded),
                        _buildReadingTile('pH', soil.soilAcidityValue(phase),
                            icon: Icons.science_rounded),
                        _buildReadingTile('EC', soil.saltLevelValue(phase),
                            icon: Icons.show_chart_rounded),
                      ],
                    )
                  : _buildReadingTile(
                      'ORP',
                      soil.getModel(phase)?.waterDepth != null
                          ? '${soil.getModel(phase)!.waterDepth.toStringAsFixed(0)} mV'
                          : '--',
                      width: 240,
                      icon: Icons.water_rounded,
                    ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReadingTile(
    String label,
    String value, {
    double width = 108,
    IconData? icon,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFF4F8F6)],
        ),
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: const Color(0xFF2D5F4C).withValues(alpha: 0.14)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: const Color(0xFF2D5F4C)),
            const SizedBox(height: 4),
          ],
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value.isEmpty ? '—' : value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black87,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ── Chat Bar ─────────────────────────────────────────────────────────────

  Widget _buildChatBar(SoilHealthState soil, LanguageProvider lang) {
    final phase = selectedTab == 0 ? 'phase1' : 'phase2';
    final messages = soil.chatHistory(phase);
    final isLoading = soil.isChatLoading(phase);
    final chatError = soil.chatErrorForPhase(phase);
    // Scroll to bottom whenever message list updates
    if (messages.isNotEmpty) _scrollChatToBottom();

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxHeight: 440),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header ────────────────────────────────────────────
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F0ED),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.smart_toy_rounded,
                  color: Color(0xFF2D5F4C),
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Field Assistant',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      'Ask about your field conditions',
                      style: TextStyle(fontSize: 11, color: Colors.black45),
                    ),
                  ],
                ),
              ),
              if (soil.hasChatSession(phase))
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F0ED),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Active',
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFF2D5F4C),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),

          if (chatError != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4E0),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFFD4A249).withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.cloud_off_rounded,
                      size: 16, color: Color(0xFFD4A249)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      chatError,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF8A6D3B),
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // ── Message list (only when there are messages) ─────────────
          if (messages.isNotEmpty) ...[
            const SizedBox(height: 14),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: ListView.builder(
                controller: _chatScrollController,
                shrinkWrap: true,
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final line = messages[index];
                  final isUser = line.role == 'user';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      mainAxisAlignment: isUser
                          ? MainAxisAlignment.end
                          : MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (!isUser) ...[
                          Container(
                            width: 28,
                            height: 28,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: const BoxDecoration(
                              color: Color(0xFFE8F0ED),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.smart_toy_rounded,
                              color: Color(0xFF2D5F4C),
                              size: 16,
                            ),
                          ),
                        ],
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: isUser
                                  ? const Color(0xFF2D5F4C)
                                  : const Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(16),
                                topRight: const Radius.circular(16),
                                bottomLeft: Radius.circular(isUser ? 16 : 4),
                                bottomRight: Radius.circular(isUser ? 4 : 16),
                              ),
                            ),
                            child: Text(
                              _stripMd(line.content),
                              style: TextStyle(
                                fontSize: 13,
                                color: isUser ? Colors.white : Colors.black87,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ] else ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.tips_and_updates_outlined,
                      color: Colors.black38, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      lang.t('ask_question'),
                      style:
                          const TextStyle(fontSize: 12, color: Colors.black45),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // ── Loading indicator ──────────────────────────────────
          if (isLoading) ...[
            const SizedBox(height: 8),
            const Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF2D5F4C),
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  'Thinking…',
                  style: TextStyle(fontSize: 12, color: Colors.black45),
                ),
              ],
            ),
          ],

          const SizedBox(height: 12),

          // ── Input row ─────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _chatController,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.send,
                  onSubmitted: isLoading
                      ? null
                      : (text) {
                          if (text.trim().isNotEmpty) {
                            soil.sendChatMessage(phase, text);
                            _chatController.clear();
                          }
                        },
                  style: const TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: lang.t('ask_question'),
                    hintStyle:
                        const TextStyle(fontSize: 14, color: Colors.black38),
                    filled: true,
                    fillColor: const Color(0xFFF5F5F5),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                          color: Color(0xFF2D5F4C), width: 1.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _chatController,
                builder: (context, value, _) {
                  final canSend = value.text.trim().isNotEmpty && !isLoading;
                  return GestureDetector(
                    onTap: canSend
                        ? () {
                            soil.sendChatMessage(phase, _chatController.text);
                            _chatController.clear();
                          }
                        : null,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: canSend
                            ? const Color(0xFF2D5F4C)
                            : const Color(0xFFE0E0E0),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.send_rounded,
                        color: canSend ? Colors.white : Colors.black26,
                        size: 20,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  Widget _buildTabButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2D5F4C) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? const Color(0xFF2D5F4C).withValues(alpha: 0.25)
                  : Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                color: isSelected ? Colors.white : Colors.black38, size: 19),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black38,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String label,
    required Color backgroundColor,
    required Color iconColor,
    required VoidCallback onTap,
    int? badgeCount,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(icon, size: 35, color: iconColor),
                ),
                if (badgeCount != null && badgeCount > 0)
                  Positioned(
                    top: -5,
                    right: -5,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD64545),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      constraints:
                          const BoxConstraints(minWidth: 25, minHeight: 25),
                      child: Center(
                        child: Text(
                          '$badgeCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}


