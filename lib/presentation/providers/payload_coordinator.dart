import 'dart:async';

import '../../domain/entities/incoming_payload.dart';
import '../../domain/entities/payload_types.dart';
import '../../domain/repositories/nearby_repository.dart';
import 'connection_provider.dart';
import 'music_provider.dart';
import 'ptt_provider.dart';

class PayloadCoordinator {
  PayloadCoordinator({
    required NearbyRepository nearbyRepository,
    required MusicProvider musicProvider,
    required PttProvider pttProvider,
    required ConnectionProvider connectionProvider,
  })  : _nearbyRepository = nearbyRepository,
        _musicProvider = musicProvider,
        _pttProvider = pttProvider,
        _connectionProvider = connectionProvider {
    _subscription = _nearbyRepository.payloads.listen(_handlePayload);
  }

  final NearbyRepository _nearbyRepository;
  final MusicProvider _musicProvider;
  final PttProvider _pttProvider;
  final ConnectionProvider _connectionProvider;
  StreamSubscription<IncomingPayload>? _subscription;

  void _handlePayload(IncomingPayload incoming) {
    final message = incoming.message;
    if (message.type == PayloadTypes.voiceStream) {
      if (_connectionProvider.isMuted(incoming.endpointId)) {
        return;
      }
      final bytes = message.voiceBytes;
      if (bytes != null) {
        _musicProvider.duckMusic();
        _pttProvider.playIncoming(bytes);
        Future.delayed(const Duration(milliseconds: 1400), () {
          _musicProvider.restoreMusic();
        });
      }
      return;
    }
    _musicProvider.handlePayload(message);
  }

  void dispose() {
    _subscription?.cancel();
  }
}
