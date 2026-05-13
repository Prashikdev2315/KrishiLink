import 'package:flutter/material.dart';

import 'api_debug_service.dart';

class ApiDebugPage extends StatefulWidget {
  const ApiDebugPage({super.key});

  @override
  State<ApiDebugPage> createState() => _ApiDebugPageState();
}

class _ApiDebugPageState extends State<ApiDebugPage> {
  final ApiDebugService _service = const ApiDebugService();

  bool _runningAll = false;

  final Map<_EndpointKey, _EndpointViewState> _states = {
    _EndpointKey.health: const _EndpointViewState(path: '/health'),
    _EndpointKey.demo: const _EndpointViewState(path: '/api/test/demo'),
    _EndpointKey.latest: const _EndpointViewState(path: '/api/esp/latest'),
  };

  Future<void> _runSingle(_EndpointKey key) async {
    setState(() {
      _states[key] = _states[key]!.copyWith(
        loading: true,
        passed: false,
        statusCode: null,
        responseTimeMs: null,
        errorMessage: null,
        responseBody: '',
        hasRun: true,
      );
    });

    final response = await _callEndpoint(key);

    final result = _evaluate(key, response);

    if (!mounted) return;
    setState(() {
      _states[key] = _states[key]!.copyWith(
        loading: false,
        passed: result.passed,
        statusCode: response.statusCode,
        responseTimeMs: response.responseTimeMs,
        errorMessage: result.message,
        responseBody: response.prettyBody,
      );
    });
  }

  Future<void> _runAllTests() async {
    if (_runningAll) return;
    setState(() => _runningAll = true);

    for (final key in _EndpointKey.values) {
      await _runSingle(key);
    }

    if (!mounted) return;
    setState(() => _runningAll = false);
  }

  Future<ApiDebugResponse> _callEndpoint(_EndpointKey key) {
    switch (key) {
      case _EndpointKey.health:
        return _service.fetchHealth();
      case _EndpointKey.demo:
        return _service.fetchDemo();
      case _EndpointKey.latest:
        return _service.fetchLatestEsp();
    }
  }

  _EvaluationResult _evaluate(_EndpointKey key, ApiDebugResponse response) {
    if (response.errorMessage != null) {
      return _EvaluationResult(false, response.errorMessage!);
    }

    final statusCode = response.statusCode;
    if (statusCode == null) {
      return const _EvaluationResult(false, 'No HTTP response');
    }

    if (key == _EndpointKey.latest && statusCode == 404) {
      return const _EvaluationResult(
        false,
        'No ESP data yet. This is expected until ingest happens.',
      );
    }

    if (statusCode != 200) {
      return _EvaluationResult(false, 'Expected HTTP 200, got $statusCode');
    }

    final json = response.jsonBody;
    if (json is! Map<String, dynamic>) {
      return const _EvaluationResult(
          false, 'Response is not a valid JSON object');
    }

    final required = _requiredKeysFor(key);
    final missing = required.where((k) => !json.containsKey(k)).toList();

    if (missing.isNotEmpty) {
      return _EvaluationResult(
          false, 'Missing required keys: ${missing.join(', ')}');
    }

    return const _EvaluationResult(true, null);
  }

  List<String> _requiredKeysFor(_EndpointKey key) {
    switch (key) {
      case _EndpointKey.health:
        return const ['status'];
      case _EndpointKey.demo:
        return const ['test_inputs', 'phase1', 'phase2', 'esp_sample'];
      case _EndpointKey.latest:
        return const ['raw_sensor_data'];
    }
  }

  String _labelFor(_EndpointKey key) {
    switch (key) {
      case _EndpointKey.health:
        return 'Test /health';
      case _EndpointKey.demo:
        return 'Test /api/test/demo';
      case _EndpointKey.latest:
        return 'Test /api/esp/latest';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Debug Page'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Base URL: ${_service.baseUrl}',
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: _runningAll ? null : _runAllTests,
                icon: _runningAll
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.playlist_play_rounded),
                label: const Text('Run All Tests'),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _EndpointKey.values
                    .map(
                      (key) => ElevatedButton(
                        onPressed: (_runningAll || _states[key]!.loading)
                            ? null
                            : () => _runSingle(key),
                        child: Text(_labelFor(key)),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView(
                  children: _EndpointKey.values
                      .map((key) => _buildEndpointCard(key, _states[key]!))
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEndpointCard(_EndpointKey key, _EndpointViewState state) {
    final badgeColor = state.loading
        ? Colors.orange
        : !state.hasRun
            ? Colors.grey
            : state.passed
                ? Colors.green
                : Colors.red;

    final badgeText = state.loading
        ? 'RUNNING'
        : !state.hasRun
            ? 'NOT RUN'
            : state.passed
                ? 'PASS'
                : 'FAIL';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    state.path,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    badgeText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildMetaChip(
                  label: 'Status: ${state.statusCode?.toString() ?? '--'}',
                ),
                _buildMetaChip(
                  label: 'Time: ${state.responseTimeMs?.toString() ?? '--'} ms',
                ),
              ],
            ),
            if (state.loading) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(),
            ],
            if (state.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                state.errorMessage!,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 8),
            const Text(
              'Response JSON',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxHeight: 180),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F4F4),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.black12),
              ),
              child: SingleChildScrollView(
                child: SelectableText(
                  state.responseBody.isEmpty
                      ? '(no response yet)'
                      : state.responseBody,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaChip({required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFEDEDED),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

enum _EndpointKey { health, demo, latest }

class _EndpointViewState {
  final String path;
  final bool loading;
  final bool hasRun;
  final bool passed;
  final int? statusCode;
  final int? responseTimeMs;
  final String? errorMessage;
  final String responseBody;

  const _EndpointViewState({
    required this.path,
    this.loading = false,
    this.hasRun = false,
    this.passed = false,
    this.statusCode,
    this.responseTimeMs,
    this.errorMessage,
    this.responseBody = '',
  });

  _EndpointViewState copyWith({
    bool? loading,
    bool? hasRun,
    bool? passed,
    int? statusCode,
    int? responseTimeMs,
    String? errorMessage,
    String? responseBody,
  }) {
    return _EndpointViewState(
      path: path,
      loading: loading ?? this.loading,
      hasRun: hasRun ?? this.hasRun,
      passed: passed ?? this.passed,
      statusCode: statusCode,
      responseTimeMs: responseTimeMs,
      errorMessage: errorMessage,
      responseBody: responseBody ?? this.responseBody,
    );
  }
}

class _EvaluationResult {
  final bool passed;
  final String? message;

  const _EvaluationResult(this.passed, this.message);
}
