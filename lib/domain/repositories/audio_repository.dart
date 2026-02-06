import 'dart:typed_data';

abstract class AudioRepository {
  Future<void> playMusic(String path);
  Future<void> pauseMusic();
  Future<void> seekMusic(Duration position);
  Stream<Duration> get positionStream;

  Future<void> startRecording();
  Future<String?> stopRecording();
  Future<void> playVoiceData(Uint8List bytes);
  Future<void> setMusicVolume(double volume);
}
