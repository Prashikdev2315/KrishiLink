import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'alert_state.dart';
import 'history_state.dart';
import 'soil_health_state.dart';
import 'language_provider.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  String _name = '';
  String _mobile = '';
  String _village = '';
  bool _isLoggingOut = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 550),
      vsync: this,
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));

    _loadProfile();
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _mobile = prefs.getString('user_mobile') ?? '';
      _name = prefs.getString('user_name') ?? 'Kisan';
      _village = prefs.getString('user_village') ?? '';
    });
  }

  Future<void> _logout() async {
    HapticFeedback.mediumImpact();
    setState(() => _isLoggingOut = true);

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_mobile');
    await prefs.remove('user_name');
    await prefs.remove('user_village');
    await prefs.remove('user_district');
    // Keep selected_language — user preference should persist across sessions

    if (!mounted) return;
    context.read<SoilHealthState>().stopAll();
    context.read<HistoryState>().clearHistory();
    context.read<AlertState>().clearAll();

    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const LoginScreen(),
        transitionsBuilder: (_, animation, __, child) => FadeTransition(
          opacity: animation,
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 400),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F1EB),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // ── Premium Header ──────────────────────────────────────
                  _buildHeader(lang),

                  const SizedBox(height: 24),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Profile Info Card ───────────────────────────
                        _buildInfoCard(lang),

                        const SizedBox(height: 20),

                        // ── Language Settings Card ──────────────────────
                        _buildLanguageCard(lang),

                        const SizedBox(height: 20),

                        // ── App Info Card ───────────────────────────────
                        _buildAppInfoCard(lang),

                        const SizedBox(height: 24),

                        // ── Logout Button ───────────────────────────────
                        _buildLogoutButton(lang),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader(LanguageProvider lang) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2D5F4C), Color(0xFF3E7A63)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
        child: Column(
          children: [
            // Avatar circle
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.18),
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.5), width: 2.5),
              ),
              child: const Icon(Icons.person_rounded,
                  size: 48, color: Colors.white),
            ),
            const SizedBox(height: 14),
            Text(
              _name.isEmpty ? lang.t('profile') : _name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 4),
            if (_mobile.isNotEmpty)
              Text(
                '+91 $_mobile',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.78),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            if (_village.isNotEmpty) ...[
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.location_on_rounded,
                      size: 14, color: Colors.white.withValues(alpha: 0.7)),
                  const SizedBox(width: 3),
                  Text(
                    _village,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── Profile Info Card ─────────────────────────────────────────────────────

  Widget _buildInfoCard(LanguageProvider lang) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitle(
            icon: Icons.badge_rounded,
            label: lang.t('profile'),
          ),
          const SizedBox(height: 14),
          _InfoRow(
              icon: Icons.phone_android_rounded,
              label: lang.t('mobile_number'),
              value: _mobile.isEmpty ? '—' : '+91 $_mobile'),
          const SizedBox(height: 10),
          _InfoRow(
              icon: Icons.location_city_rounded,
              label: lang.t('village'),
              value: _village.isEmpty ? '—' : _village),
        ],
      ),
    );
  }

  // ── Language Card ─────────────────────────────────────────────────────────

  Widget _buildLanguageCard(LanguageProvider lang) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitle(
            icon: Icons.language_rounded,
            label: lang.t('language_settings'),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: LanguageProvider.supportedLanguages.map((language) {
              final isSelected = lang.currentLanguage == language;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  lang.changeLanguage(language);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 230),
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF2D5F4C)
                        : const Color(0xFFF0EDE8),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: const Color(0xFF2D5F4C)
                                  .withValues(alpha: 0.28),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            )
                          ]
                        : [],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _languageFlag(language),
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        language,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : Colors.black.withValues(alpha: 0.65),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ── App Info Card ─────────────────────────────────────────────────────────

  Widget _buildAppInfoCard(LanguageProvider lang) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitle(
            icon: Icons.info_outline_rounded,
            label: 'Kisan Saathi',
          ),
          const SizedBox(height: 12),
          const _InfoRow(
              icon: Icons.verified_rounded,
              label: 'Version',
              value: '1.0.0'),
          const SizedBox(height: 10),
          const _InfoRow(
              icon: Icons.sensors_rounded,
              label: 'ESP32 Status',
              value: 'Integration Pending'),
          const SizedBox(height: 10),
          const _InfoRow(
              icon: Icons.cloud_off_rounded,
              label: 'Data Mode',
              value: 'Mock / Offline'),
        ],
      ),
    );
  }

  // ── Logout Button ─────────────────────────────────────────────────────────

  Widget _buildLogoutButton(LanguageProvider lang) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: _isLoggingOut ? null : _logout,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFD64545),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFD64545).withValues(alpha: 0.5),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
          shadowColor: const Color(0xFFD64545).withValues(alpha: 0.35),
        ),
        icon: _isLoggingOut
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2),
              )
            : const Icon(Icons.logout_rounded, size: 20),
        label: Text(
          _isLoggingOut ? '...' : lang.t('logout'),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }

  String _languageFlag(String language) {
    switch (language) {
      case 'Hindi':
      case 'Marathi':
        return '🇮🇳';
      case 'Tamil':
        return '🌴';
      default:
        return '🌐';
    }
  }
}

// ─── Reusable sub-widgets ──────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
      child: child,
    );
  }
}

class _CardTitle extends StatelessWidget {
  final IconData icon;
  final String label;
  const _CardTitle({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F0ED),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF2D5F4C), size: 18),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF2D5F4C)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
                fontSize: 13,
                color: Colors.black54,
                fontWeight: FontWeight.w500),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
