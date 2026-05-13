import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class RecordedVoice {
  final String path;
  final int? durationMs;

  RecordedVoice({required this.path, this.durationMs});
}

class VoiceRecordingService {
  final AudioRecorder _recorder = AudioRecorder();
  DateTime? _startedAt;

  Future<bool> ensurePermission() async {
    return _recorder.hasPermission();
  }

  Future<void> start() async {
    final allowed = await ensurePermission();
    if (!allowed) {
      throw VoicePermissionException();
    }

    final dir = await getTemporaryDirectory();
    final filePath = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

    const config = RecordConfig(
      encoder: AudioEncoder.aacLc,
      bitRate: 128000,
      sampleRate: 44100,
    );
    await _recorder.start(config, path: filePath);
    _startedAt = DateTime.now();
  }

  Future<RecordedVoice?> stop() async {
    final path = await _recorder.stop();
    final startedAt = _startedAt;
    _startedAt = null;

    if (path == null || path.isEmpty) {
      return null;
    }

    final durationMs = startedAt == null
        ? null
        : DateTime.now().difference(startedAt).inMilliseconds;

    return RecordedVoice(path: path, durationMs: durationMs);
  }

  Future<void> dispose() async {
    await _recorder.dispose();
  }
}

class VoicePermissionException implements Exception {
  @override
  String toString() => 'Microphone permission denied.';
}


