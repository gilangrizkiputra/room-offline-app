import 'dart:io';
import 'dart:typed_data';

import '../../domain/repositories/nearby_repository.dart';
import 'connection_provider.dart';
import 'ptt_payload_sender.dart';
import 'ptt_provider.dart';

class VoicePttController {
  VoicePttController({
    required NearbyRepository nearbyRepository,
    required PttProvider pttProvider,
    required ConnectionProvider connectionProvider,
  })  : _sender = PttPayloadSender(nearbyRepository),
        _pttProvider = pttProvider,
        _connectionProvider = connectionProvider;

  final PttPayloadSender _sender;
  final PttProvider _pttProvider;
  final ConnectionProvider _connectionProvider;

  Future<void> startTalking() async {
    try {
      await _pttProvider.startRecording();
    } catch (_) {
      // Ignore recorder failures for now.
    }
  }

  Future<void> stopTalking() async {
    try {
      final path = await _pttProvider.stopRecording();
      if (path == null) return;
      final receivers = _connectionProvider.connectedPeers
          .map((peer) => peer.id)
          .toList();
      if (receivers.isEmpty) return;
      final bytes = await File(path).readAsBytes();
      await _sender.sendVoice(receivers, Uint8List.fromList(bytes));
    } catch (_) {
      // Ignore recorder/IO failures for now.
    }
  }
}
