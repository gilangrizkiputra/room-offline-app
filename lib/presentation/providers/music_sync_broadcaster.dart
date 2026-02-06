import 'dart:async';

import '../../domain/repositories/nearby_repository.dart';
import 'connection_provider.dart';
import 'music_provider.dart';
import 'ptt_payload_sender.dart';

class MusicSyncBroadcaster {
  MusicSyncBroadcaster({
    required NearbyRepository nearbyRepository,
    required MusicProvider musicProvider,
    required ConnectionProvider connectionProvider,
  })  : _sender = PttPayloadSender(nearbyRepository),
        _musicProvider = musicProvider,
        _connectionProvider = connectionProvider;

  final PttPayloadSender _sender;
  final MusicProvider _musicProvider;
  final ConnectionProvider _connectionProvider;
  Timer? _timer;

  void start() {
    _timer ??= Timer.periodic(const Duration(seconds: 3), (_) async {
      if (!_connectionProvider.isHosting) return;
      final receivers = _connectionProvider.connectedPeers
          .map((peer) => peer.id)
          .toList();
      if (receivers.isEmpty) return;
      final state = _musicProvider.musicState;
      await _sender.sendMusicSync(
        receivers: receivers,
        timestamp: DateTime.now().millisecondsSinceEpoch,
        positionMs: state.positionMs,
        isPlaying: state.isPlaying,
        trackId: state.trackId,
      );
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }
}
