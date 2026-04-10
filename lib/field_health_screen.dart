import 'package:flutter/material.dart';
import 'advice_screen.dart';
import 'alerts_screen.dart';
import 'history_screen.dart';
import 'your_field_screen.dart'; // ✅ ADD THIS IMPORT

class FieldHealthScreen extends StatefulWidget {
  const FieldHealthScreen({Key? key}) : super(key: key);

  @override
  State<FieldHealthScreen> createState() => _FieldHealthScreenState();
}

class _FieldHealthScreenState extends State<FieldHealthScreen> {
  int selectedTab = 0;
  int selectedBottomNav = 1;
  bool showDetails = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F1EB),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Field Health',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: const Icon(
                        Icons.refresh,
                        color: Colors.teal,
                        size: 24,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                Row(
                  children: [
                    Expanded(
                      child: _buildTabButton(
                        label: 'Soil Prep',
                        icon: Icons.layers,
                        isSelected: selectedTab == 0,
                        onTap: () {
                          setState(() {
                            selectedTab = 0;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildTabButton(
                        label: 'Flooded Field',
                        icon: Icons.water_drop,
                        isSelected: selectedTab == 1,
                        onTap: () {
                          setState(() {
                            selectedTab = 1;
                          });
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        showDetails = !showDetails;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            showDetails ? Icons.visibility_off : Icons.visibility,
                            size: 18,
                            color: Colors.black54,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              showDetails ? 'Hide Details' : 'Show Details',
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                selectedTab == 0 ? _buildSoilPrepContent() : _buildFloodedFieldContent(),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildSoilPrepContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHealthCard(
          icon: Icons.eco,
          label: 'Nitrogen',
          status: 'Optimal',
          statusColor: const Color(0xFF4CAF50),
          statusBgColor: const Color(0xFFE8F5E9),
          progress: 0.7,
          progressColor: const Color(0xFF4CAF50),
          iconColor: const Color(0xFF4CAF50),
          iconBgColor: const Color(0xFFE8F5E9),
          value: '45 kg/ha',
        ),

        const SizedBox(height: 15),

        _buildHealthCard(
          icon: Icons.bolt,
          label: 'Phosphorus',
          status: 'High',
          statusColor: const Color(0xFFD4A249),
          statusBgColor: const Color(0xFFFFF4E0),
          progress: 0.85,
          progressColor: const Color(0xFFD4A249),
          iconColor: const Color(0xFFD4A249),
          iconBgColor: const Color(0xFFFFF8E1),
          value: '68 kg/ha',
          showWarning: true,
        ),

        const SizedBox(height: 15),

        _buildHealthCard(
          icon: Icons.water_drop,
          label: 'Potassium',
          status: 'High',
          statusColor: const Color(0xFFD4A249),
          statusBgColor: const Color(0xFFFFF4E0),
          progress: 0.8,
          progressColor: const Color(0xFFD4A249),
          iconColor: const Color(0xFFD4A249),
          iconBgColor: const Color(0xFFFFF8E1),
          value: '152 kg/ha',
          showWarning: true,
        ),

        const SizedBox(height: 15),

        _buildHealthCard(
          icon: Icons.science,
          label: 'Soil Acidity',
          status: 'Optimal',
          statusColor: const Color(0xFF4CAF50),
          statusBgColor: const Color(0xFFE8F5E9),
          progress: 0.65,
          progressColor: const Color(0xFF4CAF50),
          iconColor: const Color(0xFF4CAF50),
          iconBgColor: const Color(0xFFE8F5E9),
          value: 'pH 6.2',
          showWarning: true,
        ),

        const SizedBox(height: 15),

        _buildHealthCard(
          icon: Icons.show_chart,
          label: 'Salt Level',
          status: 'Optimal',
          statusColor: const Color(0xFF4CAF50),
          statusBgColor: const Color(0xFFE8F5E9),
          progress: 0.15,
          progressColor: const Color(0xFF4CAF50),
          iconColor: const Color(0xFF4CAF50),
          iconBgColor: const Color(0xFFE8F5E9),
          value: '0.8 dS/m',
        ),

        const SizedBox(height: 25),

        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D5F4C),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: const Icon(
                  Icons.info_outline,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Tap "Show Details" to see exact sensor values. Green means healthy, yellow needs attention, red needs action.',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFloodedFieldContent() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF5ED),
                  borderRadius: BorderRadius.circular(60),
                ),
                child: const Icon(
                  Icons.visibility,
                  size: 60,
                  color: Color(0xFFD4A249),
                ),
              ),

              const SizedBox(height: 25),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4E0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(
                      Icons.warning_amber,
                      color: Color(0xFFD4A249),
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Watch Closely',
                      style: TextStyle(
                        color: Color(0xFFD4A249),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Oxygen levels are getting low',
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2D5F4C),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.pan_tool,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Consider draining water briefly to let air in.',
                        style: TextStyle(
                          color: Color(0xFF2D5F4C),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F0ED),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D5F4C),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: const Icon(
                  Icons.info_outline,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'ORP measures oxygen in flooded soil. Healthy roots need good oxygen.',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2D5F4C) : Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.black38,
              size: 20,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black38,
                  fontSize: 16,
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

  Widget _buildHealthCard({
    required IconData icon,
    required String label,
    required String status,
    required Color statusColor,
    required Color statusBgColor,
    required double progress,
    required Color progressColor,
    required Color iconColor,
    required Color iconBgColor,
    required String value,
    bool showWarning = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showWarning)
                      Icon(
                        Icons.warning_amber,
                        color: statusColor,
                        size: 16,
                      ),
                    if (showWarning) const SizedBox(width: 5),
                    if (!showWarning)
                      Icon(
                        Icons.check_circle,
                        color: statusColor,
                        size: 16,
                      ),
                    if (!showWarning) const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        status,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              FractionallySizedBox(
                widthFactor: progress,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: progressColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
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
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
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
                  // ✅ FIX: Navigate back to home immediately
                  Navigator.of(context).pushReplacement(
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
                  // ✅ FIX: Already on this screen, do nothing
                },
              ),
              _buildBottomNavItem(
                icon: Icons.lightbulb_outline,
                label: 'Advice',
                isSelected: selectedBottomNav == 2,
                onTap: () {
                  // ✅ FIX: Navigate immediately
                  Navigator.of(context).pushReplacement(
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
                  // ✅ FIX: Navigate immediately
                  Navigator.of(context).pushReplacement(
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
                onTap: () {
                  // ✅ FIX: Navigate immediately
                  Navigator.of(context).pushReplacement(
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) => const HistoryScreen(),
                      transitionDuration: Duration.zero,
                      reverseTransitionDuration: Duration.zero,
                    ),
                  );
                },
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
      // ✅ FIX: Add behavior for better tap detection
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