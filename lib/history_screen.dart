import 'package:flutter/material.dart';
import 'your_field_screen.dart';
import 'field_health_screen.dart';
import 'advice_screen.dart';
import 'alerts_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> with AutomaticKeepAliveClientMixin {
  int selectedBottomNav = 4;

  // ✅ FIX: Keep state alive to prevent rebuilds
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // ✅ Required for AutomaticKeepAliveClientMixin

    return Scaffold(
      backgroundColor: const Color(0xFFF5F1EB),
      body: SafeArea(
        child: SingleChildScrollView(
          // ✅ FIX: Add physics for better performance
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'History',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  '4 readings recorded',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 30),

                _buildTimeline(),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildTimeline() {
    return Column(
      children: [
        // ✅ FIX: Wrap each item in RepaintBoundary for better performance
        RepaintBoundary(
          child: _buildTimelineItem(
            title: 'Soil Check',
            timestamp: '9 Feb at 21:01',
            phase: 'Phase 1 - Soil Preparation',
            statusLabel: 'Needs Attention',
            isProblem: false,
            isLast: false,
          ),
        ),

        RepaintBoundary(
          child: _buildTimelineItem(
            title: 'Soil Check',
            timestamp: '9 Feb at 21:01',
            phase: 'Phase 1 - Soil Preparation',
            statusLabel: 'Problem',
            isProblem: true,
            isLast: false,
          ),
        ),

        RepaintBoundary(
          child: _buildTimelineItem(
            title: 'Soil Check',
            timestamp: '9 Feb at 21:01',
            phase: 'Phase 1 - Soil Preparation',
            statusLabel: 'Needs Attention',
            isProblem: false,
            isLast: false,
          ),
        ),

        RepaintBoundary(
          child: _buildTimelineItem(
            title: 'Soil Check',
            timestamp: '9 Feb at 21:01',
            phase: 'Phase 1 - Soil Preparation',
            statusLabel: 'Problem',
            isProblem: true,
            isLast: true,
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineItem({
    required String title,
    required String timestamp,
    required String phase,
    required String statusLabel,
    required bool isProblem,
    required bool isLast,
  }) {
    Color dotColor = isProblem
        ? const Color(0xFFD64545)
        : const Color(0xFFD4A249);

    Color badgeBgColor = isProblem
        ? const Color(0xFFFCEBEB)
        : const Color(0xFFFFF4E0);

    Color badgeTextColor = isProblem
        ? const Color(0xFFD64545)
        : const Color(0xFFD4A249);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: Colors.black12,
                  ),
                ),
            ],
          ),

          const SizedBox(width: 20),

          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 25),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          timestamp,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black38,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          phase,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 10),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: badgeBgColor,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isProblem ? Icons.error : Icons.warning_amber,
                          color: badgeTextColor,
                          size: 16,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          statusLabel,
                          style: TextStyle(
                            color: badgeTextColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildBottomNavItem(
                icon: Icons.home,
                label: 'Home',
                isSelected: selectedBottomNav == 0,
                onTap: () {
                  // ✅ FIX: Use push instead of pushReplacement for better performance
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) => const YourFieldScreen(),
                      transitionDuration: Duration.zero,
                      reverseTransitionDuration: Duration.zero,
                    ),
                  );
                },
              ),
              _buildBottomNavItem(
                icon: Icons.eco,
                label: 'Health',
                isSelected: selectedBottomNav == 1,
                onTap: () {
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) => const FieldHealthScreen(),
                      transitionDuration: Duration.zero,
                      reverseTransitionDuration: Duration.zero,
                    ),
                  );
                },
              ),
              _buildBottomNavItem(
                icon: Icons.lightbulb_outline,
                label: 'Advice',
                isSelected: selectedBottomNav == 2,
                onTap: () {
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) => const AdviceScreen(),
                      transitionDuration: Duration.zero,
                      reverseTransitionDuration: Duration.zero,
                    ),
                  );
                },
              ),
              _buildBottomNavItem(
                icon: Icons.notifications_outlined,
                label: 'Alerts',
                isSelected: selectedBottomNav == 3,
                badgeCount: 10,
                onTap: () {
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) => const AlertsScreen(),
                      transitionDuration: Duration.zero,
                      reverseTransitionDuration: Duration.zero,
                    ),
                  );
                },
              ),
              _buildBottomNavItem(
                icon: Icons.access_time,
                label: 'History',
                isSelected: selectedBottomNav == 4,
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    int? badgeCount,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected ? const Color(0xFF4CAF50) : Colors.white60,
                size: 26,
              ),
              const SizedBox(height: 5),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? const Color(0xFF4CAF50) : Colors.white60,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          if (badgeCount != null)
            Positioned(
              top: -5,
              right: -10,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFD64545),
                  borderRadius: BorderRadius.circular(12),
                ),
                constraints: const BoxConstraints(
                  minWidth: 20,
                  minHeight: 20,
                ),
                child: Center(
                  child: Text(
                    '$badgeCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}