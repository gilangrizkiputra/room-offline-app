import 'dart:typed_data';

import '../../domain/repositories/audio_repository.dart';
import '../datasources/audio_service.dart';

class AudioRepositoryImpl implements AudioRepository {
  AudioRepositoryImpl(this._service);

  final AudioService _service;

  @override
  Stream<Duration> get positionStream => _service.positionStream;

  @override
  Future<void> pauseMusic() {
    return _service.pauseMusic();
  }

  @override
  Future<void> playMusic(String path) {
    return _service.playMusic(path);
  }

  @override
  Future<void> seekMusic(Duration position) {
    return _service.seekMusic(position);
  }

  @override
  Future<void> setMusicVolume(double volume) {
    return _service.setMusicVolume(volume);
  }

  @override
  Future<void> startRecording() {
    return _service.startRecording();
  }

  @override
  Future<String?> stopRecording() {
    return _service.stopRecording();
  }

  @override
  Future<void> playVoiceData(Uint8List bytes) {
    return _service.playVoiceData(bytes);
  }
}
