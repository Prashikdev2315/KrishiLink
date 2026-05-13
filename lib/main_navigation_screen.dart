import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'alert_state.dart';
import 'language_provider.dart';
import 'your_field_screen.dart';
import 'field_health_screen.dart';
import 'advice_screen.dart';
import 'alerts_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScreen({
    Key? key,
    this.initialIndex = 0,
  }) : super(key: key);

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
  }

  // IndexedStack keeps all screens alive — no rebuild on tab switch.
  late final List<Widget> _screens = [
    YourFieldScreen(onNavigateTo: _onTabTapped),
    const FieldHealthScreen(),
    const AdviceScreen(),
    const AlertsScreen(),
    const HistoryScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final unreadCount = context.watch<AlertState>().unreadCount;
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _AnimatedBottomNavBar(
        currentIndex: _currentIndex,
        unreadCount: unreadCount,
        lang: lang,
        onTap: _onTabTapped,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Animated Bottom Navigation Bar
// ─────────────────────────────────────────────────────────────────────────────

class _AnimatedBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final int unreadCount;
  final LanguageProvider lang;
  final ValueChanged<int> onTap;

  const _AnimatedBottomNavBar({
    required this.currentIndex,
    required this.unreadCount,
    required this.lang,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavButton(
                icon: Icons.home_rounded,
                label: lang.t('home'),
                isSelected: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavButton(
                icon: Icons.eco_rounded,
                label: lang.t('health'),
                isSelected: currentIndex == 1,
                onTap: () => onTap(1),
              ),
              _NavButton(
                icon: Icons.lightbulb_rounded,
                label: lang.t('advice'),
                isSelected: currentIndex == 2,
                onTap: () => onTap(2),
              ),
              _NavButton(
                icon: Icons.notifications_rounded,
                label: lang.t('alerts'),
                isSelected: currentIndex == 3,
                badge: unreadCount,
                onTap: () => onTap(3),
              ),
              _NavButton(
                icon: Icons.history_rounded,
                label: lang.t('history'),
                isSelected: currentIndex == 4,
                onTap: () => onTap(4),
              ),
              _NavButton(
                icon: Icons.person_rounded,
                label: lang.t('profile'),
                isSelected: currentIndex == 5,
                onTap: () => onTap(5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final int badge;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    const activeColor = Color(0xFF4CAF50);
    const inactiveColor = Color(0xFF8E8E93);
    const activeBg = Color(0xFF2D5F4C);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 12 : 8,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, anim) =>
                      ScaleTransition(scale: anim, child: child),
                  child: Icon(
                    icon,
                    key: ValueKey(isSelected),
                    color: isSelected ? activeColor : inactiveColor,
                    size: isSelected ? 22 : 20,
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeInOut,
                  child: isSelected
                      ? Row(
                          children: [
                            const SizedBox(width: 5),
                            Text(
                              label,
                              style: const TextStyle(
                                color: activeColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
            if (badge > 0)
              Positioned(
                top: -8,
                right: -10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD64545),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFF1C1C1E),
                      width: 1.5,
                    ),
                  ),
                  constraints:
                      const BoxConstraints(minWidth: 18, minHeight: 18),
                  child: Center(
                    child: Text(
                      badge > 99 ? '99+' : '$badge',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}