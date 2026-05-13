import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'soil_health_state.dart';
import 'language_provider.dart';

class FieldHealthScreen extends StatefulWidget {
  const FieldHealthScreen({Key? key}) : super(key: key);

  @override
  State<FieldHealthScreen> createState() => _FieldHealthScreenState();
}

class _FieldHealthScreenState extends State<FieldHealthScreen> {
  int selectedTab = 0; // 0 = Soil Prep, 1 = Flooded Field
  bool showDetails = false;

  bool _isOptimal(String s) => s == 'Optimal';

  bool _isCritical(String s) =>
      s == 'Too Acidic' || s == 'High' || s == 'Alkaline';

  Color _statusColor(String s) {
    if (_isOptimal(s)) return const Color(0xFF4CAF50);
    if (_isCritical(s)) return const Color(0xFFD64545);
    return const Color(0xFFD4A249);
  }

  Color _statusBg(String s) {
    if (_isOptimal(s)) return const Color(0xFFE8F5E9);
    if (_isCritical(s)) return const Color(0xFFFCEBEB);
    return const Color(0xFFFFF4E0);
  }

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
                // ── Header ─────────────────────────────────────────────
                Text(
                  lang.t('field_health'),
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Live soil and water readings',
                  style: const TextStyle(fontSize: 14, color: Colors.black45),
                ),
                const SizedBox(height: 24),

                // ── Phase Tab Buttons ───────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: _buildTabButton(
                        label: lang.t('soil_prep'),
                        icon: Icons.layers_rounded,
                        isSelected: selectedTab == 0,
                        onTap: () => setState(() => selectedTab = 0),
                      ),
                    ),
                    const SizedBox(width: 15),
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

                const SizedBox(height: 16),

                // ── Show/Hide Details toggle ────────────────────────────
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () =>
                        setState(() => showDetails = !showDetails),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            showDetails
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            size: 18,
                            color: Colors.black54,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            showDetails
                                ? lang.t('hide_details')
                                : lang.t('show_details'),
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ── Animated content switch ─────────────────────────────
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.04),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey(selectedTab),
                    child: selectedTab == 0
                        ? _buildSoilPrepContent(soil, lang)
                        : _buildFloodedFieldContent(soil, lang),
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

  // ── Phase 1 — Soil Preparation cards ─────────────────────────────────────

  Widget _buildSoilPrepContent(SoilHealthState soil, LanguageProvider lang) {
    const phase = 'phase1';
    if (!soil.isActivePhase(phase)) return _buildEmptyState(lang);

    return Column(
      children: [
        _buildHealthCard(
          icon: Icons.eco_rounded,
          label: lang.t('nitrogen'),
          status: soil.nitrogenStatus(phase),
          value: soil.nitrogenValue(phase),
          progress: soil.nitrogenProgress(phase),
        ),
        const SizedBox(height: 15),
        _buildHealthCard(
          icon: Icons.bolt_rounded,
          label: lang.t('phosphorus'),
          status: soil.phosphorusStatus(phase),
          value: soil.phosphorusValue(phase),
          progress: soil.phosphorusProgress(phase),
        ),
        const SizedBox(height: 15),
        _buildHealthCard(
          icon: Icons.grain_rounded,
          label: lang.t('potassium'),
          status: soil.potassiumStatus(phase),
          value: soil.potassiumValue(phase),
          progress: soil.potassiumProgress(phase),
        ),
        const SizedBox(height: 15),
        _buildHealthCard(
          icon: Icons.science_rounded,
          label: lang.t('soil_acidity'),
          status: soil.soilAcidityStatus(phase),
          value: soil.soilAcidityValue(phase),
          progress: soil.soilAcidityProgress(phase),
        ),
        const SizedBox(height: 15),
        _buildHealthCard(
          icon: Icons.show_chart_rounded,
          label: lang.t('salt_level'),
          status: soil.saltLevelStatus(phase),
          value: soil.saltLevelValue(phase),
          progress: soil.saltLevelProgress(phase),
        ),
      ],
    );
  }

  // ── Phase 2 — Flooded Field cards ────────────────────────────────────────

  Widget _buildFloodedFieldContent(
      SoilHealthState soil, LanguageProvider lang) {
    const phase = 'phase2';
    if (!soil.isActivePhase(phase)) return _buildEmptyState(lang);

    return Column(
      children: [
        // water_depth → Water Depth card (Phase 2 exclusive)
        _buildWaterDepthCard(soil, lang),
      ],
    );
  }

  // ── Water Depth Hero Card ─────────────────────────────────────────────────

  Widget _buildWaterDepthCard(SoilHealthState soil, LanguageProvider lang) {
    const phase = 'phase2';
    final statusColor = _statusColor(soil.waterDepthStatus(phase));
    final statusBg = _statusBg(soil.waterDepthStatus(phase));
    final isOk = _isOptimal(soil.waterDepthStatus(phase));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1565C0).withValues(alpha: 0.08),
            const Color(0xFF42A5F5).withValues(alpha: 0.05),
          ],
        ),
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF1976D2).withValues(alpha: 0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1976D2).withValues(alpha: 0.12),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2FD),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.water_rounded,
                color: Color(0xFF1976D2), size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lang.t('water_depth'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  soil.waterDepthValue(phase),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1976D2),
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: soil.waterDepthProgress(phase),
                    backgroundColor: const Color(0xFFBBDEFB),
                    color: const Color(0xFF1976D2),
                    minHeight: 7,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isOk
                      ? Icons.check_circle_rounded
                      : Icons.warning_amber_rounded,
                  color: statusColor,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Text(
                  soil.waterDepthStatus(phase),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Health Card ───────────────────────────────────────────────────────────

  Widget _buildHealthCard({
    required IconData icon,
    required String label,
    required String status,
    required double progress,
    required String value,
  }) {
    final sColor = _statusColor(status);
    final sBg = _statusBg(status);
    final isOk = _isOptimal(status);

    return Container(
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: sBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: sColor, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.black),
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: BoxConstraints(
                    maxWidth:
                        MediaQuery.of(context).size.width * 0.38),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: sBg,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isOk
                            ? Icons.check_circle_rounded
                            : Icons.warning_amber_rounded,
                        color: sColor,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          status,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: sColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: const Color(0xFFE0E0E0),
              color: sColor,
              minHeight: 8,
            ),
          ),
          if (showDetails) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Empty State ───────────────────────────────────────────────────────────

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
          const Icon(Icons.sensors_off_rounded,
              size: 52, color: Colors.black26),
          const SizedBox(height: 14),
          const Text(
            'No readings yet',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black45),
          ),
          const SizedBox(height: 4),
          const Text(
            'Press ON on the Home screen to start.',
            style: TextStyle(fontSize: 13, color: Colors.black38),
          ),
        ],
      ),
    );
  }

  // ── Tab Button ────────────────────────────────────────────────────────────

  Widget _buildTabButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(vertical: 14),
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
                color: isSelected ? Colors.white : Colors.black38,
                size: 20),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black38,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}