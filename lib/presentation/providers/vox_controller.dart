import 'dart:async';
import 'dart:io';

import 'package:record/record.dart';

import 'voice_ptt_controller.dart';

class VoxController {
  VoxController({
    required VoicePttController pttController,
    AudioRecorder? recorder,
  })  : _pttController = pttController,
        _recorder = recorder ?? AudioRecorder();

  final VoicePttController _pttController;
  final AudioRecorder _recorder;

  bool _enabled = false;
  bool _isTalking = false;
  bool _monitoring = false;
  StreamSubscription<Amplitude>? _amplitudeSub;
  Timer? _silenceTimer;

  bool get enabled => _enabled;

  Future<void> enable() async {
    _enabled = true;
    try {
      await _startMonitoring();
    } catch (_) {
      _enabled = false;
    }
  }

  Future<void> disable() async {
    _enabled = false;
    await _stopTalking();
    await _stopMonitoring();
    await _amplitudeSub?.cancel();
    _amplitudeSub = null;
  }

  void _handleAmplitude(Amplitude amplitude) {
    if (!_enabled) return;
    final db = amplitude.current;
    if (db > -40) {
      _silenceTimer?.cancel();
      if (!_isTalking) {
        _startTalking();
      }
    } else {
      _silenceTimer ??= Timer(const Duration(seconds: 1), () {
        _stopTalking();
      });
    }
  }

  Future<void> _startTalking() async {
    _isTalking = true;
    await _stopMonitoring();
    await _pttController.startTalking();
  }

  Future<void> _stopTalking() async {
    if (!_isTalking) return;
    _isTalking = false;
    _silenceTimer?.cancel();
    _silenceTimer = null;
    await _pttController.stopTalking();
    if (_enabled) {
      await _startMonitoring();
    }
  }

  Future<void> _startMonitoring() async {
    if (_monitoring) return;
    _monitoring = true;
    try {
      final path = '${Directory.systemTemp.path}/vox_monitor.m4a';
      await _recorder.start(
        const RecordConfig(),
        path: path,
      );
    } catch (_) {
      _monitoring = false;
      rethrow;
    }
    _amplitudeSub = _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 200))
        .listen(_handleAmplitude);
  }

  Future<void> _stopMonitoring() async {
    if (!_monitoring) return;
    _monitoring = false;
    await _amplitudeSub?.cancel();
    _amplitudeSub = null;
    await _recorder.stop();
  }

  void dispose() {
    _amplitudeSub?.cancel();
    _silenceTimer?.cancel();
  }
}
