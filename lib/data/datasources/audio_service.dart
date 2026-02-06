import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:record/record.dart';

class AudioService {
  AudioService({AudioPlayer? player, AudioRecorder? recorder})
      : _player = player ?? AudioPlayer(),
        _recorder = recorder ?? AudioRecorder();

  final AudioPlayer _player;
  final AudioRecorder _recorder;

  Stream<Duration> get positionStream => _player.onPositionChanged;

  Future<void> playMusic(String path) async {
    await _player.play(DeviceFileSource(path));
  }

  Future<void> pauseMusic() async {
    await _player.pause();
  }

  Future<void> seekMusic(Duration position) async {
    await _player.seek(position);
  }

  Future<void> setMusicVolume(double volume) async {
    await _player.setVolume(volume);
  }

  Future<void> startRecording() async {
    if (await _recorder.hasPermission()) {
      final path =
          '${Directory.systemTemp.path}/ptt_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(
        const RecordConfig(),
        path: path,
      );
    }
  }

  Future<String?> stopRecording() async {
    return _recorder.stop();
  }

  Future<void> playVoiceData(Uint8List bytes) async {
    await _player.play(BytesSource(bytes));
  }
}
