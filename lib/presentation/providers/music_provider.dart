import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/music_state.dart';
import '../../domain/entities/payload_message.dart';
import '../../domain/entities/payload_types.dart';
import '../../domain/repositories/audio_repository.dart';

class MusicProvider extends ChangeNotifier {
  MusicProvider(this._audioRepository)
      : _musicState = const MusicState(
          trackId: '',
          title: '',
          artist: '',
          durationMs: 0,
          positionMs: 0,
          isPlaying: false,
        ) {
    _positionSub = _audioRepository.positionStream.listen((position) {
      _musicState = _musicState.copyWith(positionMs: position.inMilliseconds);
      notifyListeners();
    });
  }

  final AudioRepository _audioRepository;
  MusicState _musicState;
  StreamSubscription<Duration>? _positionSub;

  MusicState get musicState => _musicState;

  Future<void> play(String path) async {
    await _audioRepository.playMusic(path);
    _musicState = _musicState.copyWith(isPlaying: true);
    notifyListeners();
  }

  Future<void> pause() async {
    await _audioRepository.pauseMusic();
    _musicState = _musicState.copyWith(isPlaying: false);
    notifyListeners();
  }

  Future<void> duckMusic() async {
    await _audioRepository.setMusicVolume(0.2);
  }

  Future<void> restoreMusic() async {
    await _audioRepository.setMusicVolume(1.0);
  }

  void handlePayload(PayloadMessage message) {
    if (message.type == PayloadTypes.musicSync) {
      final positionMs = message.payload['position_ms'] as int? ?? 0;
      final isPlaying = message.payload['is_playing'] as bool? ?? false;
      final trackId = message.payload['track_id'] as String? ?? '';
      _applySync(positionMs, isPlaying);
      _musicState = _musicState.copyWith(trackId: trackId);
      notifyListeners();
      return;
    }
    if (message.type == PayloadTypes.cmdPause) {
      _musicState = _musicState.copyWith(isPlaying: false);
      notifyListeners();
      return;
    }
    if (message.type == PayloadTypes.cmdPlay) {
      _musicState = _musicState.copyWith(isPlaying: true);
      notifyListeners();
    }
  }

  Future<void> _applySync(int positionMs, bool isPlaying) async {
    final diff = (positionMs - _musicState.positionMs).abs();
    if (diff > 200) {
      await _audioRepository.seekMusic(Duration(milliseconds: positionMs));
    }
    if (!isPlaying) {
      await _audioRepository.pauseMusic();
    }
    _musicState = _musicState.copyWith(
      positionMs: positionMs,
      isPlaying: isPlaying,
    );
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    super.dispose();
  }
}
