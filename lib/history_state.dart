import 'package:flutter/material.dart';

class HistoryState extends ChangeNotifier {
  final List<Map<String, dynamic>> _summaryItems = [];

  List<Map<String, dynamic>> get items => _summaryItems;

  // ✅ Keeps compatibility with old calls from your_field_screen.dart
  void addEntry({
    required String title,
    required String phase,
    required String statusLabel,
    required bool isProblem,
    Map<String, String> readings = const {},
    Map<String, String> recommendations = const {},
  }) {
    _summaryItems.insert(0, {
      'title': title,
      'timestamp': DateTime.now(),
      'phase': phase,
      'statusLabel': statusLabel,
      'isProblem': isProblem,
      'isAlertSummary': false,
      'readings': readings,
      'recommendations': recommendations,
    });
    notifyListeners();
  }

  void addAlertSummaryEntry({
    required int totalAlerts,
    required int unreadAlerts,
  }) {
    _summaryItems.insert(0, {
      'title': 'Alert Summary',
      'timestamp': DateTime.now(),
      'phase': 'Alert Center',
      'statusLabel': unreadAlerts > 0 ? 'Needs Attention' : 'Acknowledged',
      'isProblem': unreadAlerts > 0,
      'totalAlerts': totalAlerts,
      'unreadAlerts': unreadAlerts,
      'isAlertSummary': true,
    });
    notifyListeners();
  }

  void clearHistory() {
    _summaryItems.clear();
    notifyListeners();
  }

  String formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }
}