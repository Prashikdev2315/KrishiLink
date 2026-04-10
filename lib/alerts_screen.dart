import 'package:flutter/material.dart';
import 'history_screen.dart'; // ✅ Added import

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({Key? key}) : super(key: key);

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  // Track which bottom nav item is selected
  int selectedBottomNav = 3; // Alerts is selected

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F1EB), // Beige background color
      body: SafeArea(
        child: Column(
          children: [
            // Header Section
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Alerts',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const Text(
                    '10 unread',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFFD64545),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // Alerts List
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _buildAlertCard(
                    title: 'Nitrogen',
                    description: 'Nitrogen is low',
                    time: '46m ago',
                    isWarning: true,
                    hasUnreadBadge: false,
                  ),

                  const SizedBox(height: 10),

                  _buildAlertCard(
                    title: 'Soil Oxygen',
                    description: 'High risk of iron poisoning to plants',
                    time: '51m ago',
                    isWarning: false,
                    hasUnreadBadge: false,
                  ),

                  const SizedBox(height: 10),

                  _buildAlertCard(
                    title: 'Phosphorus',
                    description: 'Phosphorus is high',
                    time: '1h ago',
                    isWarning: true,
                    hasUnreadBadge: false,
                  ),

                  const SizedBox(height: 10),

                  _buildAlertCard(
                    title: 'Salt Level',
                    description: 'Salt Level is low salt',
                    time: '1h ago',
                    isWarning: true,
                    hasUnreadBadge: true,
                  ),

                  const SizedBox(height: 10),

                  _buildAlertCard(
                    title: 'Salt Level',
                    description: 'Salt Level is slightly high',
                    time: '35m ago',
                    isWarning: true,
                    hasUnreadBadge: true,
                  ),

                  const SizedBox(height: 10),

                  _buildAlertCard(
                    title: 'Soil Acidity',
                    description: 'Soil Acidity is too acidic',
                    time: '44m ago',
                    isWarning: false,
                    hasUnreadBadge: true,
                  ),

                  const SizedBox(height: 10),

                  _buildAlertCard(
                    title: 'Soil Oxygen',
                    description: 'Oxygen levels are getting low',
                    time: '53m ago',
                    isWarning: true,
                    hasUnreadBadge: true,
                  ),

                  const SizedBox(height: 10),

                  _buildAlertCard(
                    title: 'Potassium',
                    description: 'Potassium is low',
                    time: '1h ago',
                    isWarning: true,
                    hasUnreadBadge: true,
                  ),

                  const SizedBox(height: 10),

                  _buildAlertCard(
                    title: 'Soil Acidity',
                    description: 'Soil Acidity is slightly alkaline',
                    time: '36m ago',
                    isWarning: true,
                    hasUnreadBadge: true,
                  ),

                  const SizedBox(height: 10),

                  _buildAlertCard(
                    title: 'Soil Oxygen',
                    description: 'Plants may face oxygen stress',
                    time: '44m ago',
                    isWarning: false,
                    hasUnreadBadge: true,
                  ),

                  const SizedBox(height: 10),

                  _buildAlertCard(
                    title: 'Soil Acidity',
                    description: 'Soil Acidity is too acidic',
                    time: '53m ago',
                    isWarning: false,
                    hasUnreadBadge: true,
                  ),

                  const SizedBox(height: 10),

                  _buildAlertCard(
                    title: 'Potassium',
                    description: 'Potassium is high',
                    time: '54m ago',
                    isWarning: true,
                    hasUnreadBadge: true,
                  ),

                  const SizedBox(height: 10),

                  _buildAlertCard(
                    title: 'Phosphorus',
                    description: 'Phosphorus is high',
                    time: '1h ago',
                    isWarning: true,
                    hasUnreadBadge: true,
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  // Alert Card Widget
  Widget _buildAlertCard({
    required String title,
    required String description,
    required String time,
    required bool isWarning,
    required bool hasUnreadBadge,
  }) {
    // Color scheme based on alert type
    Color bgColor = isWarning
        ? const Color(0xFFFFF8E8)  // Light yellow for warnings
        : const Color(0xFFFCEBEB);  // Light red for critical

    Color iconBgColor = isWarning
        ? const Color(0xFFFFF4E0)
        : const Color(0xFFFCE4E4);

    Color iconColor = isWarning
        ? const Color(0xFFD4A249)  // Yellow
        : const Color(0xFFD64545);  // Red

    Color titleColor = isWarning
        ? const Color(0xFFD4A249)
        : const Color(0xFFD64545);

    IconData iconData = isWarning
        ? Icons.warning_amber
        : Icons.error;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              iconData,
              color: iconColor,
              size: 24,
            ),
          ),

          const SizedBox(width: 15),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // Time and Badge
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  Text(
                    time,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black38,
                    ),
                  ),
                  if (hasUnreadBadge) ...[
                    const SizedBox(width: 5),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD64545),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Bottom Navigation Bar Widget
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
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
              ),
              _buildBottomNavItem(
                icon: Icons.eco,
                label: 'Health',
                isSelected: selectedBottomNav == 1,
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              _buildBottomNavItem(
                icon: Icons.lightbulb_outline,
                label: 'Advice',
                isSelected: selectedBottomNav == 2,
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              _buildBottomNavItem(
                icon: Icons.notifications_outlined,
                label: 'Alerts',
                isSelected: selectedBottomNav == 3,
                badgeCount: 10,
                onTap: () {
                  // Already on this screen
                },
              ),
              // ✅ History with Navigation
              _buildBottomNavItem(
                icon: Icons.access_time,
                label: 'History',
                isSelected: selectedBottomNav == 4,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const HistoryScreen(),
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

  // Bottom Navigation Item Widget
  Widget _buildBottomNavItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    int? badgeCount,
  }) {
    return GestureDetector(
      onTap: onTap,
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
          // Badge for bottom nav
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