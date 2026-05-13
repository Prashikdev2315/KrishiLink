import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'alert_state.dart';
import 'soil_health_state.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({Key? key}) : super(key: key);

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final alertState = context.read<AlertState>();
      final soil = context.read<SoilHealthState>();
      alertState.syncAlertsFromSoilState(soil);
    });
  }

  Future<void> _refreshAlerts() async {
    final alertState = context.read<AlertState>();
    final soil = context.read<SoilHealthState>();
    alertState.syncAlertsFromSoilState(soil);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Alerts synced from sensor data'),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        duration: const Duration(milliseconds: 1200),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final alertState = context.watch<AlertState>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F1EB),
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Alerts',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        alertState.unreadCount > 0
                            ? '${alertState.unreadCount} unread'
                            : 'All caught up!',
                        style: TextStyle(
                          fontSize: 14,
                          color: alertState.unreadCount > 0
                              ? const Color(0xFFD64545)
                              : Colors.black45,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  // Refresh button
                  GestureDetector(
                    onTap: alertState.isLoading ? null : _refreshAlerts,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(50),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: alertState.isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF2D5F4C),
                              ),
                            )
                          : const Icon(Icons.refresh_rounded,
                              color: Color(0xFF2D5F4C), size: 22),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Alert List ──────────────────────────────────────────────
            Expanded(
              child: alertState.error != null && alertState.alerts.isEmpty
                  ? _buildErrorState(alertState.error!)
                  : alertState.alerts.isEmpty
                  ? _buildEmptyState()
                  : RefreshIndicator(
                      onRefresh: _refreshAlerts,
                      color: const Color(0xFF2D5F4C),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        itemCount: alertState.alerts.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final alert = alertState.alerts[index];
                          return GestureDetector(
                            onTap: () {
                              context.read<AlertState>().markAsRead(index);
                            },
                            child: _buildAlertCard(
                              title: alert['title'] as String,
                              description: alert['description'] as String,
                              time: alertState.timeAgoFrom(
                                  alert['createdAt'] as DateTime),
                              isWarning: alert['isWarning'] as bool,
                              hasUnreadBadge: alert['isUnread'] as bool,
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 62, color: Colors.black26),
            const SizedBox(height: 14),
            const Text(
              'Unable to load alerts',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.black45),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.notifications_none_rounded,
              size: 64, color: Colors.black26),
          SizedBox(height: 16),
          Text(
            'No alerts',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black45,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'You\'re all caught up!',
            style: TextStyle(fontSize: 14, color: Colors.black38),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard({
    required String title,
    required String description,
    required String time,
    required bool isWarning,
    required bool hasUnreadBadge,
  }) {
    final bgColor =
        isWarning ? const Color(0xFFFFF8E8) : const Color(0xFFFCEBEB);
    final iconBgColor =
        isWarning ? const Color(0xFFFFF4E0) : const Color(0xFFFCE4E4);
    final iconColor =
        isWarning ? const Color(0xFFD4A249) : const Color(0xFFD64545);
    final titleColor =
        isWarning ? const Color(0xFFD4A249) : const Color(0xFFD64545);
    final iconData =
        isWarning ? Icons.warning_amber_rounded : Icons.error_rounded;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: hasUnreadBadge ? bgColor : bgColor.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(15),
        border: hasUnreadBadge
            ? Border.all(color: iconColor.withValues(alpha: 0.3), width: 1)
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(iconData, color: iconColor, size: 24),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(fontSize: 13, color: Colors.black54),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                time,
                style: const TextStyle(fontSize: 12, color: Colors.black38),
              ),
              if (hasUnreadBadge) ...[
                const SizedBox(height: 6),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: iconColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}