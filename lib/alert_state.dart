import 'package:flutter/material.dart';
import 'api_service.dart';
import 'soil_health_state.dart';

class AlertState extends ChangeNotifier {
  List<Map<String, dynamic>> _alerts = [];
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get alerts => _alerts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get unreadCount => _alerts.where((a) => a['isUnread'] == true).length;

  AlertState();

  Future<void> refreshAlerts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.alerts();
      _alerts = _parseAlerts(response);
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Map<String, dynamic>> _parseAlerts(Map<String, dynamic> response) {
    final rawItems = response['alerts'] ??
        response['items'] ??
        response['data'] ??
        response['results'];

    if (rawItems is! List) return <Map<String, dynamic>>[];

    return rawItems.whereType<Map>().map((raw) {
      final item = raw.map((k, v) => MapEntry(k.toString(), v));
      final severity = (item['severity'] ?? item['level'] ?? '').toString();
      final createdAtRaw =
          item['created_at'] ?? item['createdAt'] ?? item['timestamp'];
      final createdAt = _parseDateTime(createdAtRaw);

      return {
        'id': (item['id'] ?? item['alert_id'] ?? createdAt.toIso8601String())
            .toString(),
        'title': (item['title'] ?? item['metric'] ?? item['name'] ?? 'Alert')
            .toString(),
        'description': (item['description'] ??
                item['message'] ??
                item['detail'] ??
                item['advice'] ??
                '')
            .toString(),
        'isWarning': _parseIsWarning(item, severity),
        'createdAt': createdAt,
        'isUnread': _parseIsUnread(item),
      };
    }).toList();
  }

  DateTime _parseDateTime(Object? value) {
    if (value is String) {
      return DateTime.tryParse(value)?.toLocal() ?? DateTime.now();
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value, isUtc: true).toLocal();
    }
    return DateTime.now();
  }

  bool _parseIsWarning(Map<String, dynamic> item, String severity) {
    if (item['isWarning'] is bool) return item['isWarning'] as bool;
    if (item['is_warning'] is bool) return item['is_warning'] as bool;
    final normalized = severity.trim().toLowerCase();
    return normalized != 'critical' &&
        normalized != 'error' &&
        normalized != 'high';
  }

  bool _parseIsUnread(Map<String, dynamic> item) {
    if (item['isUnread'] is bool) return item['isUnread'] as bool;
    if (item['is_unread'] is bool) return item['is_unread'] as bool;
    if (item['is_read'] is bool) return !(item['is_read'] as bool);
    return true;
  }

  void clearAll() {
    _alerts = [];
    _error = null;
    _isLoading = false;
    notifyListeners();
  }

  /// Generates alerts locally from the current [SoilHealthState] — no network call.
  /// Replaces the broken /api/alerts endpoint.
  void syncAlertsFromSoilState(SoilHealthState soil) {
    final generated = <Map<String, dynamic>>[];

    void addIfNeeded(
        String phase, String label, String status, String value) {
      if (status.isEmpty || status == 'Optimal') return;
      final isCritical = status == 'Too Acidic' ||
          status == 'High' ||
          status == 'Alkaline';
      final advice = _quickAdvice(label, status);
      generated.add({
        'id': '$phase-$label',
        'title': label,
        'description': '$label is $status ($value).${
          advice.isNotEmpty ? ' $advice' : ''}',
        'isWarning': !isCritical,
        'createdAt': DateTime.now(),
        'isUnread': true,
      });
    }

    for (final phase in ['phase1', 'phase2']) {
      if (!soil.isActivePhase(phase)) continue;
      if (phase == 'phase1') {
        addIfNeeded(phase, 'Nitrogen',
            soil.nitrogenStatus(phase), soil.nitrogenValue(phase));
        addIfNeeded(phase, 'Phosphorus',
            soil.phosphorusStatus(phase), soil.phosphorusValue(phase));
        addIfNeeded(phase, 'Potassium',
            soil.potassiumStatus(phase), soil.potassiumValue(phase));
        addIfNeeded(phase, 'Soil pH',
            soil.soilAcidityStatus(phase), soil.soilAcidityValue(phase));
        addIfNeeded(phase, 'Salt Level (EC)',
            soil.saltLevelStatus(phase), soil.saltLevelValue(phase));
      } else {
        addIfNeeded(phase, 'Water Depth',
            soil.waterDepthStatus(phase), soil.waterDepthValue(phase));
      }
    }

    _alerts = generated;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }

  String _quickAdvice(String label, String status) {
    if (status == 'Low') return 'Consider increasing $label.';
    if (status == 'High') return 'Consider reducing $label.';
    if (status == 'Too Acidic') return 'Apply lime to raise soil pH.';
    if (status == 'Alkaline') return 'Apply sulfur or acidifying fertilizer.';
    return '';
  }

  void markAsRead(int index) {
    if (index >= 0 && index < _alerts.length) {
      if (_alerts[index]['isUnread'] == true) {
        _alerts[index]['isUnread'] = false;
        notifyListeners();
      }
    }
  }

  /// Removes the alert at [index] from the list entirely.
  /// Used by swipe-to-dismiss so Dismissible does not error.
  void removeAlert(int index) {
    if (index >= 0 && index < _alerts.length) {
      _alerts.removeAt(index);
      notifyListeners();
    }
  }

  String timeAgoFrom(DateTime createdAt) {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}