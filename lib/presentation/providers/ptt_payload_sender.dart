import 'dart:typed_data';

import '../../domain/entities/payload_message.dart';
import '../../domain/entities/payload_types.dart';
import '../../domain/repositories/nearby_repository.dart';

class PttPayloadSender {
  PttPayloadSender(this._nearbyRepository);

  final NearbyRepository _nearbyRepository;

  Future<void> sendMusicSync({
    required List<String> receivers,
    required int timestamp,
    required int positionMs,
    required bool isPlaying,
    required String trackId,
  }) async {
    await _nearbyRepository.sendPayload(
      receivers,
      PayloadMessage(
        type: PayloadTypes.musicSync,
        payload: {
          'timestamp': timestamp,
          'position_ms': positionMs,
          'is_playing': isPlaying,
          'track_id': trackId,
        },
      ),
    );
  }

  Future<void> sendCommand(
    List<String> receivers,
    String command,
  ) async {
    await _nearbyRepository.sendPayload(
      receivers,
      PayloadMessage(type: command),
    );
  }

  Future<void> sendVoice(List<String> receivers, Uint8List bytes) async {
    await _nearbyRepository.sendVoiceStream(receivers, bytes);
  }
}
