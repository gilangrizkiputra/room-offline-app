import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../../domain/repositories/audio_repository.dart';

class PttProvider extends ChangeNotifier {
  PttProvider(this._audioRepository);

  final AudioRepository _audioRepository;
  bool _isRecording = false;

  bool get isRecording => _isRecording;

  Future<void> startRecording() async {
    _isRecording = true;
    notifyListeners();
    await _audioRepository.startRecording();
  }

  Future<String?> stopRecording() async {
    _isRecording = false;
    notifyListeners();
    return _audioRepository.stopRecording();
  }

  Future<void> playIncoming(Uint8List bytes) async {
    await _audioRepository.playVoiceData(bytes);
  }
}
