import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'soil_health_state.dart';
import 'language_provider.dart';

/// Strips common LLM markdown markers from display text.
String _clean(String text) => text
    .replaceAll('**', '')
    .replaceAll('\n## ', '\n')
    .replaceAll('\n# ', '\n')
    .replaceAll('\n* ', '\n\u2022 ')
    .trim();

class AdviceScreen extends StatefulWidget {
  const AdviceScreen({Key? key}) : super(key: key);

  @override
  State<AdviceScreen> createState() => _AdviceScreenState();
}

class _AdviceScreenState extends State<AdviceScreen> {
  int _selectedPhase = 1;

  String _fmt(double v) => v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final soil = context.watch<SoilHealthState>();
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F1EB),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ────────────────────────────────────────────
                Text(
                  lang.t('advice'),
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 120),
                  child: Text(
                    _selectedPhase == 1 ? lang.t('phase_1') : lang.t('phase_2'),
                    key: ValueKey(_selectedPhase),
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black45,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ── Phase Selector ─────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: _buildPhaseButton(
                        label: 'Phase 1',
                        icon: Icons.layers_rounded,
                        isSelected: _selectedPhase == 1,
                        onTap: () => setState(() => _selectedPhase = 1),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildPhaseButton(
                        label: 'Phase 2',
                        icon: Icons.water_drop_rounded,
                        isSelected: _selectedPhase == 2,
                        onTap: () => setState(() => _selectedPhase = 2),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // ── Content ────────────────────────────────────────────
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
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
                    key: ValueKey(_selectedPhase),
                    child: _selectedPhase == 1
                        ? (soil.isLoadingPhase('phase1')
                            ? _buildAdviceUnavailable(
                                isLoading: true,
                                errorText: null,
                              )
                            : (!soil.isActivePhase('phase1')
                                ? _buildEmptyState(lang)
                                : (!soil.hasAdviceForPhase('phase1')
                                    ? _buildAdviceUnavailable(
                                        isLoading:
                                            soil.isAdviceLoading('phase1'),
                                        errorText:
                                            soil.adviceErrorForPhase('phase1'),
                                      )
                                    : _buildPhase1Content(soil, lang))))
                        : (soil.isLoadingPhase('phase2')
                            ? _buildAdviceUnavailable(
                                isLoading: true,
                                errorText: null,
                              )
                            : (!soil.isActivePhase('phase2')
                                ? _buildEmptyState(lang)
                                : (!soil.hasAdviceForPhase('phase2')
                                    ? _buildAdviceUnavailable(
                                        isLoading:
                                            soil.isAdviceLoading('phase2'),
                                        errorText:
                                            soil.adviceErrorForPhase('phase2'),
                                      )
                                    : _buildPhase2Content(soil, lang)))),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Phase 1 — Soil Preparation ────────────────────────────────────────────

  Widget _buildPhase1Content(SoilHealthState soil, LanguageProvider lang) {
    const phase = 'phase1';
    final llmText = _clean(soil.llmRecommendation(phase));
    return Column(
      children: [
        // Header gradient card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2D5F4C), Color(0xFF3E7A63)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.layers_rounded,
                    color: Colors.white, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lang.t('phase1_recommendations'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Based on live soil sensor data',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        if (llmText.isNotEmpty) ...[
          _buildServerRecommendationBanner(llmText),
          const SizedBox(height: 12),
        ],

        // 7 fertiliser metric tiles
        _buildMetricCard(
          icon: Icons.grass_rounded,
          label: lang.t('urea'),
          value: '${_fmt(soil.ureaKgPerAcre(phase))} kg/acre',
          accentColor: const Color(0xFF2E7D32),
          bgColor: const Color(0xFFE8F5E9),
        ),
        const SizedBox(height: 10),
        _buildMetricCard(
          icon: Icons.science_rounded,
          label: lang.t('dap'),
          value: '${_fmt(soil.dapKgPerAcre(phase))} kg/acre',
          accentColor: const Color(0xFF1565C0),
          bgColor: const Color(0xFFE3F2FD),
        ),
        const SizedBox(height: 10),
        _buildMetricCard(
          icon: Icons.bolt_rounded,
          label: lang.t('mop'),
          value: '${_fmt(soil.mopKgPerAcre(phase))} kg/acre',
          accentColor: const Color(0xFF6A1B9A),
          bgColor: const Color(0xFFF3E5F5),
        ),
        const SizedBox(height: 10),
        _buildMetricCard(
          icon: Icons.circle_outlined,
          label: lang.t('lime'),
          value: '${_fmt(soil.limeKgPerAcre(phase))} kg/acre',
          accentColor: const Color(0xFFBF360C),
          bgColor: const Color(0xFFFBE9E7),
        ),
        const SizedBox(height: 10),
        _buildMetricCard(
          icon: Icons.scatter_plot_rounded,
          label: lang.t('gypsum'),
          value: '${_fmt(soil.gypsumKgPerAcre(phase))} kg/acre',
          accentColor: const Color(0xFF795548),
          bgColor: const Color(0xFFEFEBE9),
        ),
        const SizedBox(height: 10),
        _buildMetricCard(
          icon: Icons.trending_up_rounded,
          label: lang.t('low_ec_boost'),
          value: '${_fmt(soil.lowEcFertilizerBoostKg(phase))} kg',
          accentColor: const Color(0xFFF57F17),
          bgColor: const Color(0xFFFFFDE7),
        ),
        const SizedBox(height: 10),
        _buildMetricCard(
          icon: Icons.water_drop_rounded,
          label: lang.t('water_required'),
          value: '${_fmt(soil.waterRequiredLiters(phase))} L',
          accentColor: const Color(0xFF0277BD),
          bgColor: const Color(0xFFE1F5FE),
        ),

        const SizedBox(height: 16),

        // Tips banner
        _buildTipsBanner(lang),
      ],
    );
  }

  // ── Phase 2 — Flooded Field ────────────────────────────────────────────────

  Widget _buildPhase2Content(SoilHealthState soil, LanguageProvider lang) {
    const phase = 'phase2';
    final llmText = _clean(soil.llmRecommendation(phase));
    final depthStatus = soil.waterDepthStatus(phase);
    final isOptimal = depthStatus == 'Optimal';
    final isLow = depthStatus == 'Low';
    final depthValue = soil.waterDepthValue(phase);
    final orpLiters = soil.getModel(phase)?.serverOrpFloodWaterLiters;

    final bool hasOrpRecommendation = orpLiters != null;
    final double signedOrpLiters = orpLiters ?? 0.0;
    final double absOrpLiters = signedOrpLiters.abs();

    String orpDirectionText;
    if (!hasOrpRecommendation) {
      orpDirectionText = 'ORP recommendation unavailable.';
    } else if (signedOrpLiters > 0) {
      orpDirectionText =
          '+${_fmt(absOrpLiters)} L: Add water to the field (flooding needed).';
    } else if (signedOrpLiters < 0) {
      orpDirectionText =
          '-${_fmt(absOrpLiters)} L: Reduce/drain water from the field.';
    } else {
      orpDirectionText =
          '0.0 L: No ORP-based flood-water adjustment required now.';
    }

    // Dynamic recommendation text
    String conditionText;
    String rec1, rec2, rec3;
    Color headerColor;

    if (isOptimal) {
      headerColor = const Color(0xFF2E7D32);
      conditionText = 'Field water level is in the optimal range. '
          'Maintain current irrigation schedule.';
      rec1 = hasOrpRecommendation
          ? 'Apply ORP recommendation: $orpDirectionText'
          : 'Continue monitoring water depth every 6-8 hours';
      rec2 = 'No additional irrigation needed at this time';
      rec3 = 'Check for weed growth in standing water';
    } else if (isLow) {
      headerColor = const Color(0xFFD4A249);
      conditionText = 'Water depth is below optimal ($depthValue). '
          'Irrigation is recommended.';
      rec1 = hasOrpRecommendation
          ? 'Apply ORP recommendation: $orpDirectionText'
          : 'Add water until depth reaches 5-15 cm';
      rec2 = 'Check irrigation inlet for blockages';
      rec3 = 'Apply water in the early morning to reduce evaporation';
    } else {
      headerColor = const Color(0xFFD64545);
      conditionText = 'Water depth is above optimal ($depthValue). '
          'Risk of root oxygen stress.';
      rec1 = hasOrpRecommendation
          ? 'Apply ORP recommendation: $orpDirectionText'
          : 'Open drainage outlet to reduce water level below 15 cm';
      rec2 = 'Monitor for yellowing leaves — iron toxicity risk';
      rec3 = 'Avoid fertiliser application until water normalises';
    }

    return Column(
      children: [
        // Hero water depth status card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                headerColor,
                headerColor.withValues(alpha: 0.75),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.water_rounded,
                        color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang.t('phase2_recommendations'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Water Depth: $depthValue — $depthStatus',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.82),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'ORP Flood Water: $orpDirectionText',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: soil.waterDepthProgress(phase),
                  backgroundColor: Colors.white.withValues(alpha: 0.25),
                  color: Colors.white,
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                conditionText,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Recommendations card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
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
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F0ED),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.tips_and_updates_rounded,
                        color: Color(0xFF2D5F4C), size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Action Recommendations',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildRecRow(icon: Icons.looks_one_rounded, text: rec1),
              const SizedBox(height: 10),
              _buildRecRow(icon: Icons.looks_two_rounded, text: rec2),
              const SizedBox(height: 10),
              _buildRecRow(icon: Icons.looks_3_rounded, text: rec3),
              if (llmText.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Divider(height: 18),
                _buildRecRow(
                  icon: Icons.record_voice_over_rounded,
                  text: llmText,
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Soil data snapshot
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.analytics_rounded,
                      color: Color(0xFF2D5F4C), size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Soil Data Snapshot',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Water depth is Phase 2's actual sensor reading
              _buildSnapshotRow(lang.t('water_depth'),
                  soil.waterDepthValue(phase),
                  soil.waterDepthStatus(phase)),
              // Soil readings (N/P/K/pH/EC) come from Phase 1 sensor
              if (soil.isActivePhase('phase1')) ...[
                _buildSnapshotRow(lang.t('nitrogen'),
                    soil.nitrogenValue('phase1'),
                    soil.nitrogenStatus('phase1')),
                _buildSnapshotRow(lang.t('phosphorus'),
                    soil.phosphorusValue('phase1'),
                    soil.phosphorusStatus('phase1')),
                _buildSnapshotRow(lang.t('potassium'),
                    soil.potassiumValue('phase1'),
                    soil.potassiumStatus('phase1')),
                _buildSnapshotRow(lang.t('soil_acidity'),
                    soil.soilAcidityValue('phase1'),
                    soil.soilAcidityStatus('phase1')),
                _buildSnapshotRow(lang.t('salt_level'),
                    soil.saltLevelValue('phase1'),
                    soil.saltLevelStatus('phase1')),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Widget _buildMetricCard({
    required IconData icon,
    required String label,
    required String value,
    required Color accentColor,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accentColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                  fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            value,
            style: TextStyle(
                fontSize: 16, color: accentColor, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _buildRecRow({required IconData icon, required String text}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF2D5F4C), size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
                fontSize: 14, color: Colors.black87, height: 1.45),
          ),
        ),
      ],
    );
  }

  Widget _buildSnapshotRow(String label, String value, String status) {
    Color c = status == 'Optimal'
        ? const Color(0xFF4CAF50)
        : (status == 'Low' || status == 'Too Acidic'
            ? const Color(0xFFD4A249)
            : const Color(0xFFD64545));
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(fontSize: 13, color: Colors.black54)),
          ),
          Text(value,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: c.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(status,
                style: TextStyle(
                    fontSize: 11, color: c, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildTipsBanner(LanguageProvider lang) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: const Color(0xFF4CAF50).withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded,
              color: Color(0xFF2E7D32), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              lang.t('info_message'),
              style: const TextStyle(
                  fontSize: 13, color: Color(0xFF2E7D32), height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(LanguageProvider lang) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Icon(Icons.tips_and_updates_outlined,
              size: 52, color: Colors.black26),
          const SizedBox(height: 14),
          const Text(
            'No data available',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black45),
          ),
          const SizedBox(height: 4),
          const Text(
            'Press ON on the Home screen to generate advice.',
            style: TextStyle(fontSize: 13, color: Colors.black38),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAdviceUnavailable({
    required bool isLoading,
    required String? errorText,
  }) {
    final message = isLoading
        ? 'Waiting for advice from server...'
        : (errorText?.isNotEmpty == true
            ? errorText!
            : 'Advice not available from server. Please try again.');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD64545).withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          isLoading
              ? const SizedBox(
                  width: 44,
                  height: 44,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.8,
                    color: Color(0xFF2D5F4C),
                  ),
                )
              : const Icon(
                  Icons.cloud_off_rounded,
                  size: 52,
                  color: Color(0xFFD64545),
                ),
          const SizedBox(height: 14),
          Text(
            isLoading ? 'Fetching Advice' : 'Advice Unavailable',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Colors.black45, height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _buildServerRecommendationBanner(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4EF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2D5F4C).withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.support_agent_rounded,
            color: Color(0xFF2D5F4C),
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                height: 1.45,
                color: Color(0xFF244D3D),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhaseButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2D5F4C) : Colors.white,
          borderRadius: BorderRadius.circular(14),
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
                size: 18, color: isSelected ? Colors.white : Colors.black45),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black54,
                  fontSize: 15,
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
